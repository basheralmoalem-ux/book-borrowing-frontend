import 'dart:async';

import 'package:flutter/material.dart';

import 'package:basheer_flutter_my_first_app/core/constants/app_colors.dart';
import 'package:basheer_flutter_my_first_app/core/widgets/async_state_view.dart';
import 'package:basheer_flutter_my_first_app/core/widgets/custom_button.dart';
import 'package:basheer_flutter_my_first_app/features/catalog/data/mock_books.dart';
import 'package:basheer_flutter_my_first_app/features/catalog/models/book_model.dart';

class MyOrdersScreen extends StatefulWidget {
  final List<Map<String, dynamic>>? initialMockOrders;
  final Duration autoAdvanceInterval;
  final void Function(String orderId, String nextStatus)? onMockStatusChanged;

  const MyOrdersScreen({
    super.key,
    this.initialMockOrders,
    this.autoAdvanceInterval = const Duration(seconds: 4),
    this.onMockStatusChanged,
  });

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  static const List<String> _statusFlow = <String>[
    'preparing',
    'shipped',
    'received',
  ];

  bool _isLoading = false;
  String? _errorMessage;

  late List<Map<String, dynamic>> _mockOrders;
  Timer? _autoProgressTimer;

	@override
void initState() {
  super.initState();
  final List<Map<String, dynamic>> defaults = _defaultMockOrders();

  if (widget.initialMockOrders != null) {
    final List<Map<String, dynamic>> passed = widget.initialMockOrders!
        .map((Map<String, dynamic> o) => _cloneOrder(o))
        .toList();
    final Set<String> passedIds = passed
        .map((Map<String, dynamic> o) => (o['id'] ?? '').toString())
        .toSet();

    _mockOrders = <Map<String, dynamic>>[
      ...passed,
      ...defaults.where(
        (Map<String, dynamic> o) =>
            !passedIds.contains((o['id'] ?? '').toString()),
      ),
    ];
  } else {
    _mockOrders = defaults;
  }

  _startAutoProgressTimer();
}


  @override
  void dispose() {
    _autoProgressTimer?.cancel();
    super.dispose();
  }

  void _startAutoProgressTimer() {
    _autoProgressTimer?.cancel();
    _autoProgressTimer = Timer.periodic(widget.autoAdvanceInterval, (_) {
      if (!mounted) return;
      _advancePendingOrders();
    });
  }

  void _advancePendingOrders() {
    bool changedAny = false;
    final List<String> updates = <String>[];

    for (final Map<String, dynamic> order in _mockOrders) {
      final String id = (order['id'] ?? '').toString();
      final String current = (order['status'] ?? 'preparing').toString();
      final int idx = _statusFlow.indexOf(current);
      if (idx >= 0 && idx < _statusFlow.length - 1) {
        final String nextStatus = _statusFlow[idx + 1];
        order['status'] = nextStatus;
        changedAny = true;
        updates.add('$id:$nextStatus');
        widget.onMockStatusChanged?.call(id, nextStatus);
      }
    }

    if (changedAny && mounted) {
      setState(() {});
      if (updates.isNotEmpty) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 2),
            content: Text('تحديث تلقائي للحالة: ${updates.join(' ، ')}'),
          ),
        );
      }
    }
  }

  String _formatDate(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  List<Map<String, dynamic>> _defaultMockOrders() {
    if (mockBooks.isEmpty) return <Map<String, dynamic>>[];

    final BookModel first = mockBooks.first;
    final BookModel second =
        mockBooks.length > 1 ? mockBooks[1] : mockBooks.first;
    final DateTime now = DateTime.now();

    return <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'MOCK-101',
        'status': 'preparing',
        'location': 'Damascus - Baramkeh',
        'payment_method': 'credit',
        'total': first.price,
        'created_at': _formatDate(now),
        'items': <Map<String, dynamic>>[
          <String, dynamic>{
            'book_id': first.id,
            'title': first.title,
            'quantity': 1,
            'return_date': _formatDate(now.add(const Duration(days: 7))),
          },
        ],
      },
      <String, dynamic>{
        'id': 'MOCK-102',
        'status': 'shipped',
        'location': 'Damascus - Mezzeh',
        'payment_method': 'credit',
        'total': second.price,
        'created_at': _formatDate(now.subtract(const Duration(days: 2))),
        'items': <Map<String, dynamic>>[
          <String, dynamic>{
            'book_id': second.id,
            'title': second.title,
            'quantity': 1,
            'return_date': _formatDate(now.add(const Duration(days: 14))),
          },
        ],
      },
    ];
  }

  Map<String, dynamic> _cloneOrder(Map<String, dynamic> order) {
    final List<Map<String, dynamic>> rawItems =
        (order['items'] as List<dynamic>? ?? const <dynamic>[])
            .map((dynamic e) => Map<String, dynamic>.from(e as Map))
            .toList();
    return <String, dynamic>{
      ...order,
      'items': rawItems,
    };
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'preparing':
        return 'قيد التحضير';
      case 'shipped':
        return 'تم الإرسال';
      case 'received':
        return 'مستلمة';
      default:
        return status;
    }
  }

  Color _statusColor(String status, ColorScheme scheme) {
    switch (status) {
      case 'preparing':
        return AppColors.accent;
      case 'shipped':
        return scheme.primary;
      case 'received':
        return Colors.teal.shade700;
      default:
        return scheme.secondary;
    }
  }

  Future<void> _refreshMockOrders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        title: const Text('My Orders'),
      ),
      body: AsyncStateView(
        isLoading: _isLoading,
        errorMessage: _errorMessage,
        onRetry: _refreshMockOrders,
        child: _mockOrders.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Text('لا توجد طلبات حالياً.'),
                      const SizedBox(height: 12),
                      CustomButton(
                        label: 'تحميل بيانات تجريبية',
                        onPressed: () {
                          setState(() => _mockOrders = _defaultMockOrders());
                          _startAutoProgressTimer();
                        },
                      ),
                    ],
                  ),
                ),
              )
            : RefreshIndicator(
                onRefresh: _refreshMockOrders,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _mockOrders.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Map<String, dynamic> order = _mockOrders[index];
                    final String id = (order['id'] ?? '').toString();
                    final String status =
                        (order['status'] ?? 'preparing').toString();
                    final String location = (order['location'] ?? '').toString();
                    final String payment =
                        (order['payment_method'] ?? 'credit').toString();
                    final double total =
                        (order['total'] as num?)?.toDouble() ?? 0;
                    final List<dynamic> items =
                        (order['items'] as List<dynamic>? ?? const <dynamic>[]);
                    final Color badgeColor = _statusColor(status, scheme);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  'Order #$id',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: scheme.primary,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: badgeColor.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: badgeColor),
                                  ),
                                  child: Text(
                                    _statusLabel(status),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: badgeColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('Location: $location'),
                            Text('Payment: $payment'),
                            Text('Total: \$${total.toStringAsFixed(2)}'),
                            if (items.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 8),
                              ...items.map((dynamic raw) {
                                final Map<String, dynamic> item =
                                    raw as Map<String, dynamic>;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    '• ${item['title']} (x${item['quantity']}) — Return: ${item['return_date']}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                );
                              }),
                            ],
                            const SizedBox(height: 12),
                            Row(
                              children: _statusFlow.map((String step) {
                                final int currentIdx = _statusFlow.indexOf(status);
                                final int stepIdx = _statusFlow.indexOf(step);
                                final bool done = stepIdx <= currentIdx;
                                return Expanded(
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 2),
                                    padding: const EdgeInsets.symmetric(vertical: 6),
                                    decoration: BoxDecoration(
                                      color: done
                                          ? scheme.primary.withValues(alpha: 0.14)
                                          : theme.cardColor,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: done
                                            ? scheme.primary
                                            : theme.dividerColor,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        _statusLabel(step),
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          fontWeight: done
                                              ? FontWeight.w700
                                              : FontWeight.w400,
                                          color: done
                                              ? scheme.primary
                                              : theme.hintColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(growable: false),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}