import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:basheer_flutter_my_first_app/features/orders/data/models/cart_item_model.dart';
import 'package:basheer_flutter_my_first_app/features/orders/data/models/order_model.dart';

/// Domain-specific exception thrown by [OrderService] for HTTP and contract errors.
class OrderApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;

  const OrderApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  @override
  String toString() =>
      'OrderApiException(statusCode: $statusCode, message: $message)';
}

/// Callback that resolves the current Sanctum bearer token.
typedef OrderTokenProvider = Future<String?> Function();

/// Dio-backed network service for borrower orders aligned with Laravel API contracts.
class OrderService {
  static const String _defaultTokenKey = 'auth_token';

  final Dio _dio;
  final OrderTokenProvider? _tokenProvider;
  final FlutterSecureStorage _storage;

OrderService({
    required String baseUrl,
    Dio? dio,
    this._tokenProvider,
    FlutterSecureStorage? storage,
  }) : _storage = storage ?? const FlutterSecureStorage(),
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: _normalizeBaseUrl(baseUrl),
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                headers: const {
                  'Accept': 'application/json',
                  'Content-Type': 'application/json',
                },
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (
          RequestOptions options,
          RequestInterceptorHandler handler,
        ) async {
          if (!options.headers.containsKey('Authorization')) {
            final String? token = await _resolveToken();
            if (token != null && token.trim().isNotEmpty) {
              options.headers['Authorization'] = 'Bearer ${token.trim()}';
            }
          }
          handler.next(options);
        },
      ),
    );
  }

  static String _normalizeBaseUrl(String baseUrl) {
    final String trimmed = baseUrl.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  Future<String?> _resolveToken() async {
    final OrderTokenProvider? provider = _tokenProvider;
    if (provider != null) {
      return provider();
    }
    return _storage.read(key: _defaultTokenKey);
  }

  /// Fetches the authenticated borrower's orders from GET /orders.
  Future<List<OrderModel>> fetchOrders() async {
    try {
      final Response<dynamic> response = await _dio.get<dynamic>('/orders');
      final List<dynamic> rows = _extractOrderList(response.data);
      return rows
          .map<OrderModel>(
            (dynamic row) => OrderModel.fromJson(row as Map<String, dynamic>),
          )
          .toList(growable: false);
    } on DioException catch (e) {
      throw _mapDioException(e, 'Failed to load orders.');
    }
  }

  /// Creates a new order via POST /orders matching StoreOrderRequest.
  ///
  /// Stock decrements are handled exclusively by the backend; do not mutate
  /// local BookModel quantities here.
  Future<OrderModel> createOrder({
    required String location,
    required List<CartItemModel> items,
    required String paymentMethod,
  }) async {
    final String trimmedLocation = location.trim();
    if (trimmedLocation.isEmpty) {
      throw const OrderApiException(message: 'Location is required.');
    }

    final String trimmedPaymentMethod = paymentMethod.trim();
    if (trimmedPaymentMethod.isEmpty) {
      throw const OrderApiException(message: 'Payment method is required.');
    }

    if (items.isEmpty) {
      throw const OrderApiException(message: 'At least one item is required.');
    }

    // Deduplicate by bookId to satisfy Laravel's distinct rule on items.*.book_id.
    final Map<String, CartItemModel> uniqueItems = <String, CartItemModel>{};
    for (final CartItemModel item in items) {
      final String key = item.bookId.trim();
      if (key.isNotEmpty) {
        uniqueItems.putIfAbsent(key, () => item);
      }
    }

    if (uniqueItems.isEmpty) {
      throw const OrderApiException(message: 'Cart items are invalid.');
    }

    final Map<String, dynamic> payload = <String, dynamic>{
      'location': trimmedLocation,
      'payment_method': trimmedPaymentMethod,
      'items': uniqueItems.values
          .map((CartItemModel item) => item.toOrderItemJson())
          .toList(growable: false),
    };

    try {
      final Response<dynamic> response =
          await _dio.post<dynamic>('/orders', data: payload);
      return OrderModel.fromJson(_extractOrderMap(response.data));
    } on DioException catch (e) {
      throw _mapDioException(e, 'Failed to create order.');
    }
  }

  /// Updates an order's lifecycle status via PATCH /orders/{order}/status.
  ///
  /// Maps [OrderStatus.shipped] to the backend's 'sent' value.
  Future<OrderModel> updateOrderStatus({
    required String orderId,
    required OrderStatus status,
  }) async {
    final String trimmedId = orderId.trim();
    if (trimmedId.isEmpty) {
      throw const OrderApiException(message: 'Order ID is required.');
    }

    try {
      final Response<dynamic> response = await _dio.patch<dynamic>(
        '/orders/$trimmedId/status',
        data: <String, dynamic>{'status': status.apiValue},
      );

      final dynamic data = response.data;
      if (data is Map && (data.containsKey('data') || data.containsKey('id'))) {
        return OrderModel.fromJson(_extractOrderMap(data));
      }

      return OrderModel(
        id: trimmedId,
        status: status,
        paymentMethod: '',
        location: '',
        createdAt: DateTime.now(),
        items: const <CartItemModel>[],
      );
    } on DioException catch (e) {
      throw _mapDioException(e, 'Failed to update order status.');
    }
  }

  List<Map<String, dynamic>> _extractOrderList(dynamic payload) {
    final dynamic candidate =
        payload is Map && payload.containsKey('data') ? payload['data'] : payload;

    if (candidate is! List<dynamic>) {
      return const <Map<String, dynamic>>[];
    }

    final List<Map<String, dynamic>> result = <Map<String, dynamic>>[];
    for (final dynamic entry in candidate) {
      if (entry is Map<dynamic, dynamic>) {
        result.add(Map<String, dynamic>.from(entry));
      }
    }
    return result;
  }

  Map<String, dynamic> _extractOrderMap(dynamic payload) {
    if (payload is Map<dynamic, dynamic>) {
      final Map<String, dynamic> map = Map<String, dynamic>.from(payload);
      final dynamic data = map['data'];
      if (data is Map<dynamic, dynamic>) {
        return Map<String, dynamic>.from(data);
      }
      return map;
    }
    return const <String, dynamic>{};
  }

 OrderApiException _mapDioException(
     DioException error,
     String fallbackMessage,
     )
   {
      final int? statusCode = error.response?.statusCode;
      final dynamic body = error.response?.data;

      String message = fallbackMessage;
      final Map<String, List<String>> fieldErrors = <String, List<String>>{};

      if (body is Map<dynamic, dynamic>) {
      final dynamic rawMessage = body['message'];
      if (rawMessage is String && rawMessage.trim().isNotEmpty) {
        message = rawMessage.trim();
      }

      final dynamic rawErrors = body['errors'];
      if (rawErrors is Map<dynamic, dynamic>) {
        rawErrors.forEach((dynamic key, dynamic value) {
          if (value is List<dynamic>) {
            fieldErrors[key.toString()] = value
                .map((dynamic e) => e.toString())
                .toList(growable: false);
          }
        });
      }
     } else if (error.message != null && error.message!.trim().isNotEmpty) {
      message = error.message!.trim();
      }

     return OrderApiException(
      message: message,
      statusCode: statusCode,
      fieldErrors: fieldErrors,
    );
  }
}      
