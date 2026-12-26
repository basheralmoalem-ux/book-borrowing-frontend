import 'package:flutter_test/flutter_test.dart';
import 'package:basheer_flutter_my_first_app/features/orders/data/models/book_model.dart';
import 'package:basheer_flutter_my_first_app/features/orders/data/models/cart_item_model.dart';
import 'package:basheer_flutter_my_first_app/features/orders/data/models/order_model.dart';

void main() {
  group('CartItemModel', () {
    test('parses flat OrderResource item and serializes toOrderItemJson', () {
      final item = CartItemModel.fromJson({
        'book_id': 12,
        'title': 'Clean Code',
        'quantity': 2,
        'return_date': '2026-12-30',
      });

      expect(item.bookId, '12');
      expect(item.title, 'Clean Code');
      expect(item.quantity, 2);
      expect(item.price, 0.0);

      expect(item.toOrderItemJson(), {
        'book_id': 12,
        'quantity': 2,
        'return_date': '2026-12-30',
      });
    });

    test('uses fallback chains for nested book/pivot and copyWith stays immutable', () {
      final original = CartItemModel.fromJson({
        'pivot': {
          'book_id': ' 45 ',
          'quantity': '3',
          'return_date': '2026-12-28',
        },
        'book': {
          'id': 45,
          'title': 'Dart in Action',
          'price': '19.5',
        },
      });

      final updated = original.copyWith(quantity: 1);

      expect(original.quantity, 3);
      expect(updated.quantity, 1);
      expect(updated.title, 'Dart in Action');
      expect(updated.price, 19.5);
      expect(updated.toOrderItemJson()['book_id'], 45);
    });
  });

  group('OrderModel', () {
    test('maps shipped <-> sent and handles wrapped data + null user_id', () {
      final order = OrderModel.fromJson({
        'data': {
          'id': 9,
          'status': 'sent',
          'payment_method': 'cash',
          'location': 'Damascus',
          'created_at': '2026-12-25T10:00:00Z',
          'items': [
            {
              'book_id': 3,
              'title': 'Algorithms',
              'quantity': 1,
              'return_date': '2026-12-31',
            },
          ],
        },
      });

      expect(order.id, '9');
      expect(order.userId, isNull);
      expect(order.totalAmount, isNull);
      expect(order.status, OrderStatus.shipped);
      expect(order.status.apiValue, 'sent');
      expect(order.items.length, 1);
    });
  });

  group('BookModel', () {
    test('handles category fallbacks and availability flag', () {
      final book = BookModel.fromJson({
        'id': '7',
        'title': 'Operating Systems',
        'author': 'Silberschatz',
        'category_id': '4',
        'category': {'id': 4, 'name': 'CS'},
        'quantity': '0',
        'price': '25',
        'description': 'Core reference',
      });

      expect(book.categoryId, 4);
      expect(book.categoryName, 'CS');
      expect(book.quantity, 0);
      expect(book.price, 25.0);
      expect(book.isAvailable, isFalse);
    });
  });

  group('Edge cases & contract checks', () {
    test('CartItemModel handles malformed numbers and invalid date safely', () {
      final item = CartItemModel.fromJson({
        'book_id': ' 42 ',
        'title': 'DDD',
        'quantity': 'not_a_number',
        'price': 'bad_price',
        'return_date': 'invalid-date',
      });

      expect(item.bookId, '42');
      expect(item.quantity, 1);
      expect(item.price, 0.0);

      final payload = item.toOrderItemJson();
      expect(
        RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(payload['return_date'] as String),
        isTrue,
      );
      expect(payload.containsKey('title'), isFalse);
      expect(payload.containsKey('price'), isFalse);
    });

    test('OrderStatus maps sent/shipped and omits null optional fields in toJson', () {
      expect(OrderStatus.fromString('SENT'), OrderStatus.shipped);
      expect(OrderStatus.fromString('unknown'), OrderStatus.preparing);
      expect(OrderStatus.shipped.apiValue, 'sent');

      final order = OrderModel.fromJson({
        'id': 1,
        'status': 'shipped',
        'payment_method': 'cash',
        'location': 'Damascus',
        'created_at': 'not-a-date',
        'items': [],
      });

      final json = order.toJson();
      expect(json['status'], 'sent');
      expect(json.containsKey('user_id'), isFalse);
      expect(json.containsKey('total_amount'), isFalse);
    });

    test('BookModel keeps stock unchanged on copyWith and handles string category', () {
      final book = BookModel.fromJson({
        'id': 5,
        'title': 'Refactoring',
        'author': 'Fowler',
        'category': 'Architecture',
        'quantity': 3,
        'price': 30,
        'description': '',
      });

      final copy = book.copyWith(title: 'Refactoring 2nd Ed');
      expect(book.title, 'Refactoring');
      expect(copy.quantity, 3);
      expect(book.categoryName, 'Architecture');
      expect(book.categoryId, 0);
    });
  });
}