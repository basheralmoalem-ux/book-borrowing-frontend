import 'package:flutter/material.dart';
import 'package:basheer_flutter_my_first_app/core/constants/app_colors.dart';
import 'package:basheer_flutter_my_first_app/core/widgets/async_state_view.dart';
import 'package:basheer_flutter_my_first_app/core/widgets/custom_button.dart';
import 'package:basheer_flutter_my_first_app/features/catalog/data/mock_books.dart';
import 'package:basheer_flutter_my_first_app/features/catalog/models/book_model.dart';
import 'package:basheer_flutter_my_first_app/features/catalog/screens/home_screen.dart';
import 'package:basheer_flutter_my_first_app/features/orders/presentation/screens/my_orders_screen.dart';

class CartCheckoutScreen extends StatefulWidget {
  final ValueChanged<Map<String, dynamic>>? onMockOrderSubmitted;

  const CartCheckoutScreen({
    super.key,
    this.onMockOrderSubmitted,
  });

  @override
  State<CartCheckoutScreen> createState() => _CartCheckoutScreenState();
}

class _CartCheckoutScreenState extends State<CartCheckoutScreen> {
  static const String _paymentMethod = 'credit';

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _locationController =
      TextEditingController(text: 'دمشق - البرامكة');
  final TextEditingController _paymentNotesController = TextEditingController();

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  late final List<Map<String, dynamic>> _mockCartItems =
      _buildCartItemsFromMockBooks();

  List<Map<String, dynamic>> _buildCartItemsFromMockBooks() {
    final List<BookModel> availableBooks =
        mockBooks.where((BookModel b) => b.isAvailable).take(2).toList();
    final List<Map<String, dynamic>> items = <Map<String, dynamic>>[];

    for (int i = 0; i < availableBooks.length; i++) {
      final BookModel book = availableBooks[i];
      items.add(<String, dynamic>{
        'book_id': book.id,
        'title': book.title,
        'price': book.price,
        'quantity': 1,
        'max_quantity': book.availableQuantity,
        'return_date': DateTime.now().add(Duration(days: (i + 1) * 7)),
      });
    }
    return items;
  }

  @override
  void dispose() {
    _locationController.dispose();
    _paymentNotesController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pickReturnDate(int index) async {
    final DateTime now = DateTime.now();
    final DateTime minDate = DateTime(now.year, now.month, now.day + 1);
    final DateTime current = _mockCartItems[index]['return_date'] as DateTime;
    final DateTime initialDate = current.isBefore(minDate) ? minDate : current;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: minDate,
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    if (picked == null) return;

    setState(() {
      _mockCartItems[index]['return_date'] = picked;
    });
  }

  void _changeQuantity(int index, int delta) {
    final int currentQty = _mockCartItems[index]['quantity'] as int;
    final int maxQty = (_mockCartItems[index]['max_quantity'] as int?) ?? 99;
    final int nextQty = currentQty + delta;
    if (delta > 0 && nextQty > maxQty) return;

    setState(() {
      if (nextQty <= 0) {
        _mockCartItems.removeAt(index);
      } else {
        _mockCartItems[index]['quantity'] = nextQty;
      }
    });
  }

  Future<void> _submitMockOrder() async {
    if (_mockCartItems.isEmpty) {
      setState(() => _errorMessage = 'السلة فارغة.');
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _errorMessage = null;
      _isSubmitting = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 350));

    final Map<String, Map<String, dynamic>> uniqueItems =
        <String, Map<String, dynamic>>{};
    for (final Map<String, dynamic> item in _mockCartItems) {
      final String id = (item['book_id'] as String).trim();
      if (id.isNotEmpty) {
        uniqueItems.putIfAbsent(id, () => Map<String, dynamic>.from(item));
      }
    }

    final List<Map<String, dynamic>> payloadItems = uniqueItems.values
        .map((Map<String, dynamic> item) => <String, dynamic>{
              'book_id': item['book_id'],
              'title': item['title'],
              'quantity': item['quantity'],
              'price': item['price'],
              'return_date': _formatDate(item['return_date'] as DateTime),
            })
        .toList(growable: false);

    final double total = payloadItems.fold<double>(
      0,
      (double sum, Map<String, dynamic> item) =>
          sum + (((item['price'] as num?)?.toDouble() ?? 0) * (item['quantity'] as int)),
    );

    final Map<String, dynamic> mockOrder = <String, dynamic>{
      'id': 'MOCK-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      'status': 'preparing',
      'location': _locationController.text.trim(),
      'payment_method': _paymentMethod,
      'payment_notes': _paymentNotesController.text.trim(),
      'total': total,
      'items': payloadItems,
    };

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _mockCartItems.clear();
    });

    widget.onMockOrderSubmitted?.call(mockOrder);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم إنشاء الطلب التجريبي #${mockOrder['id']}')),
    );

    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MyOrdersScreen(
          initialMockOrders: <Map<String, dynamic>>[mockOrder],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    final double subtotal = _mockCartItems.fold<double>(
      0,
      (double sum, Map<String, dynamic> item) =>
          sum + (((item['price'] as num?)?.toDouble() ?? 0) * (item['quantity'] as int)),
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        title: const Text('السلة واتمام الطلب'),
        leading: IconButton(
          tooltip: 'العودة للمكتبة',
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
              );
            }
          },
        ),
        actions: <Widget>[
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const MyOrdersScreen()),
              );
            },
            icon: Icon(Icons.receipt_long, color: colorScheme.onPrimary),
            label: Text(
              'طلباتي',
              style: TextStyle(color: colorScheme.onPrimary),
            ),
          ),
        ],
      ),
      body: AsyncStateView(
        isLoading: _isLoading,
        errorMessage: _errorMessage,
        onRetry: () => setState(() {
          _isLoading = false;
          _errorMessage = null;
        }),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              if (_mockCartItems.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('لا توجد كتب في السلة حالياً.')),
                  ),
                )
              else
                ...List<Widget>.generate(_mockCartItems.length, (int i) {
                  final Map<String, dynamic> item = _mockCartItems[i];
                  final String title = item['title'] as String;
                  final double price = (item['price'] as num?)?.toDouble() ?? 0;
                  final int quantity = item['quantity'] as int;
                  final DateTime returnDate = item['return_date'] as DateTime;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ),
                              Text(
                                '\$${(price * quantity).toStringAsFixed(2)}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: <Widget>[
                              IconButton(
                                onPressed: () => _changeQuantity(i, -1),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text('$quantity'),
                              IconButton(
                                onPressed: () => _changeQuantity(i, 1),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                              const Spacer(),
                              OutlinedButton.icon(
                                onPressed: () => _pickReturnDate(i),
                                icon: const Icon(Icons.event_available, size: 18),
                                label: Text('Return: ${_formatDate(returnDate)}'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: colorScheme.primary,
                                  side: const BorderSide(color: AppColors.accent),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 8),
              TextFormField(
                controller: _locationController,
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'الموقع مطلوب.';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  filled: true,
                  fillColor: theme.cardColor,
                  labelText: 'Location',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.credit_card, color: colorScheme.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'طريقة الدفع',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      _paymentMethod,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _paymentNotesController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: theme.cardColor,
                  labelText: 'ملاحظات التوصيل ,(اختياري)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.6),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'المبلغ الكلي',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '\$${subtotal.toStringAsFixed(2)}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              CustomButton(
                label: 'تأكيد الطلب',
                isLoading: _isSubmitting,
                onPressed: _submitMockOrder,
              ),
            ],
          ),
        ),
      ),
    );
  }
}