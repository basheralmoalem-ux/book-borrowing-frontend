import 'cart_item_model.dart';

// represents the lifecycle state of an order
// while mapping "shipped" to the backends "sent" status contract 
enum OrderStatus {
  preparing,
  shipped,
  received;

  static OrderStatus fromString(String? value) {
    switch (value?.toLowerCase().trim()) {
      case 'sent':
      case 'shipped':
        return OrderStatus.shipped;
      case 'received':
        return OrderStatus.received;
      case 'preparing':
      default:
        return OrderStatus.preparing;
    }
  }

  String get apiValue {
    switch (this) {
      case OrderStatus.shipped:
        return 'sent';
      case OrderStatus.received:
        return 'received';
      case OrderStatus.preparing:
        return 'preparing';
    }
  }
}

class OrderModel {
  final String id;
  final String? userId;
  final OrderStatus status;
  final String paymentMethod;
  final String location;
  final DateTime createdAt;
  final List<CartItemModel> items;
  final double? totalAmount;

  const OrderModel({
    required this.id,
    this.userId,
    this.status = OrderStatus.preparing,
    this.paymentMethod = '',
    this.location = '',
    required this.createdAt,
    this.items = const [],
    this.totalAmount,
  });

// handle the data coming form the backend to convert the order response
// from (GET/orders , Post/orders,or Patch/ orders) to OrderModel
  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> source = _asMap(json['data']) ?? json;
    final dynamic rawItems = source['items'];
    final List<CartItemModel> items = <CartItemModel>[];
// checking if the "items" is a list then runs throuhg all the component
    if (rawItems is List) {
      for (final dynamic entry in rawItems) {
        final Map<String, dynamic>? itemMap = _asMap(entry);
        if (itemMap != null) {
          items.add(CartItemModel.fromJson(itemMap));
        }
      }
    }
// reading optional fields
    final dynamic rawTotal = source['total_amount'];
    final dynamic rawUserId = source['user_id'];

    return OrderModel(
      id: (source['id'] ?? '').toString(),
      userId: rawUserId == null ? null : rawUserId.toString(),
      status: OrderStatus.fromString(source['status']?.toString()),
      paymentMethod: (source['payment_method'] ?? '').toString(),
      location: (source['location'] ?? '').toString(),
      createdAt: _parseDate(source['created_at']),
      items: items,
      totalAmount: rawTotal == null ? null : _parseDouble(rawTotal),
    );
  }

// creates a Map<String, dynamic> with the keys that fits  with the backend
// by using "status.apiValue" and items through "toOrderItemJson()"
// passing "user_id" and "total_amount" if they werent null
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (userId != null) 'user_id': userId,
      'status': status.apiValue,
      'payment_method': paymentMethod,
      'location': location,
      'created_at': createdAt.toIso8601String(),
      'items': items.map((e) => e.toOrderItemJson()).toList(),
      if (totalAmount != null) 'total_amount': totalAmount,
    };
  }

// returns a copy of this [OrderModel] with only the provided fields updated
  OrderModel copyWith({
    String? id,
    String? userId,
    OrderStatus? status,
    String? paymentMethod,
    String? location,
    DateTime? createdAt,
    List<CartItemModel>? items,
    double? totalAmount,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }

// normalizes every dynamic "map" to "Map<String, dynamic>?" avoiding cast errors , returns null when fail
  static Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

// parse numeric value inro nullable "double , triming string inputs"
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }

// pars ISO date string to [DateTime], if fails it fall back to [DateTime.now] avoiding any errors
  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value.trim()) ?? DateTime.now();
    }
    return DateTime.now();
  }
}