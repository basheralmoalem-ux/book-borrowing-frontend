import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:basheer_flutter_my_first_app/features/orders/data/models/cart_item_model.dart';
import 'package:basheer_flutter_my_first_app/features/orders/data/models/order_model.dart';
import 'package:basheer_flutter_my_first_app/features/orders/data/services/order_service.dart';

typedef _AdapterHandler = Future<ResponseBody> Function(RequestOptions options);

class _FakeAdapter implements HttpClientAdapter {
  final _AdapterHandler handler;
  final List<RequestOptions> recordedRequests = <RequestOptions>[];

  _FakeAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    recordedRequests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Object body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>['application/json'],
    },
  );
}

Dio _buildTestDio(_FakeAdapter adapter) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.httpClientAdapter = adapter;
  return dio;
}

void main() {
  group('OrderService', () {
    test(
      'fetchOrders unwraps data envelope, maps sent to shipped, and sends Bearer token',
      () async {
        final _FakeAdapter adapter = _FakeAdapter((RequestOptions options) async {
          expect(options.method, 'GET');
          expect(options.path, '/orders');
          expect(options.headers['Authorization'], 'Bearer test-token');

          return _jsonResponse(<String, dynamic>{
            'data': <dynamic>[
              <String, dynamic>{
                'id': '10',
                'status': 'sent',
                'payment_method': 'cash',
                'location': 'Damascus',
                'created_at': '2026-12-20T10:00:00Z',
                'items': <dynamic>[
                  <String, dynamic>{
                    'book_id': 3,
                    'title': 'Clean Code',
                    'quantity': 1,
                    'return_date': '2026-12-30',
                  },
                ],
              },
            ],
          });
        });

        final OrderService service = OrderService(
          baseUrl: 'https://example.test/api/',
          dio: _buildTestDio(adapter),
          tokenProvider: () async => 'test-token',
        );

        final List<OrderModel> orders = await service.fetchOrders();

        expect(orders, hasLength(1));
        expect(orders.first.id, '10');
        expect(orders.first.status, OrderStatus.shipped);
        expect(orders.first.items.first.bookId, '3');
      },
    );

    test(
      'createOrder validates inputs, deduplicates items by bookId, and formats payload',
      () async {
        final _FakeAdapter adapter = _FakeAdapter((RequestOptions options) async {
          expect(options.method, 'POST');
          expect(options.path, '/orders');

          final Map<String, dynamic> body =
              options.data as Map<String, dynamic>;
          final List<dynamic> items = body['items'] as List<dynamic>;

          expect(body['location'], 'Mezzeh');
          expect(body['payment_method'], 'cash');
          expect(items, hasLength(1));
          expect(items.first['book_id'], 7);
          expect(items.first['quantity'], 1);
          expect(items.first['return_date'], '2026-12-31');

          return _jsonResponse(
            <String, dynamic>{
              'id': '55',
              'status': 'preparing',
              'payment_method': 'cash',
              'location': 'Mezzeh',
              'created_at': '2026-12-25T12:00:00Z',
              'items': items,
            },
            statusCode: 201,
          );
        });

        final OrderService service = OrderService(
          baseUrl: 'https://example.test/api',
          dio: _buildTestDio(adapter),
          tokenProvider: () async => 'token',
        );

        final CartItemModel first = CartItemModel(
          bookId: '7',
          title: 'Dart in Action',
          quantity: 1,
          price: 15.0,
          returnDate: DateTime(2026, 12, 31),
        );
        final CartItemModel duplicate = CartItemModel(
          bookId: ' 7 ',
          title: 'Dart in Action',
          quantity: 2,
          price: 15.0,
          returnDate: DateTime(2027, 1, 5),
        );

        final OrderModel created = await service.createOrder(
          location: '  Mezzeh  ',
          paymentMethod: ' cash ',
          items: <CartItemModel>[first, duplicate],
        );

        expect(created.id, '55');
        expect(adapter.recordedRequests, hasLength(1));

        await expectLater(
          () => service.createOrder(
            location: '   ',
            paymentMethod: 'cash',
            items: <CartItemModel>[first],
          ),
          throwsA(isA<OrderApiException>()),
        );
        expect(adapter.recordedRequests, hasLength(1));
      },
    );

    test(
      'updateOrderStatus sends apiValue and maps 422 validation errors',
      () async {
        int patchCalls = 0;

        final _FakeAdapter adapter = _FakeAdapter((RequestOptions options) async {
          expect(options.method, 'PATCH');
          expect(options.path, '/orders/55/status');
          patchCalls++;

          if (patchCalls == 1) {
            expect(options.data, <String, dynamic>{'status': 'sent'});
            return _jsonResponse(<String, dynamic>{'ok': true}, statusCode: 200);
          }

          expect(options.data, <String, dynamic>{'status': 'received'});
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: options,
              statusCode: 422,
              data: <String, dynamic>{
                'message': 'The given data was invalid.',
                'errors': <String, dynamic>{
                  'status': <String>['Invalid transition'],
                },
              },
            ),
          );
        });

        final OrderService service = OrderService(
          baseUrl: 'https://example.test/api',
          dio: _buildTestDio(adapter),
          tokenProvider: () async => 'token',
        );

        final OrderModel fallbackOrder = await service.updateOrderStatus(
          orderId: '55',
          status: OrderStatus.shipped,
        );
        expect(fallbackOrder.id, '55');
        expect(fallbackOrder.status, OrderStatus.shipped);

        try {
          await service.updateOrderStatus(
            orderId: '55',
            status: OrderStatus.received,
          );
          fail('Expected OrderApiException');
        } on OrderApiException catch (e) {
          expect(e.statusCode, 422);
          expect(e.message, 'The given data was invalid.');
          expect(e.fieldErrors['status'], <String>['Invalid transition']);
        }
      },
    );
  });
}