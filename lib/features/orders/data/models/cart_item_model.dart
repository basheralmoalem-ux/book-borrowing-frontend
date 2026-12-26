class CartItemModel {
  final String bookId;
  final String title;
  final int quantity;
  final double price;
  final DateTime returnDate;
 //constructor
  const CartItemModel({
    required this.bookId,
    required this.title,
    this.quantity = 1,
    this.price = 0.0,
    required this.returnDate,
  });

//  convert the JSON comming from the Back_end (OrderResource), to values that can be assigned to the object.
  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? bookMap = _asStringKeyMap(json['book']);
    final Map<String, dynamic>? pivotMap = _asStringKeyMap(json['pivot']);

    final dynamic rawReturnDate = json['return_date'] ?? pivotMap?['return_date'];
    final dynamic rawQuantity = json['quantity'] ?? pivotMap?['quantity'];
    final dynamic rawTitle = json['title'] ?? bookMap?['title'] ?? '';
    final dynamic rawPrice = json['price'] ?? bookMap?['price'] ?? 0.0;
    final dynamic rawBookId = json['book_id'] ??
        pivotMap?['book_id'] ??
        bookMap?['id'] ??
        json['id'] ??
        '';

    return CartItemModel(
      bookId: rawBookId.toString().trim(),
      title: rawTitle.toString(),
      quantity: _parseInt(rawQuantity, fallback: 1),
      price: _parseDouble(rawPrice, fallback: 0.0),
      returnDate: _parseDate(rawReturnDate),
    );
  }

// convert the values we send to the back-end when making order (POST/orders) (StoreOrderRequest)
// with the needed fields
  Map<String, dynamic> toOrderItemJson() {
    final int? parsedBookId = int.tryParse(bookId.trim());//turning book id to integer
    return {
      'book_id': parsedBookId ?? bookId,
      'quantity': quantity,
      'return_date': _formatDateOnly(returnDate), // making the date format (YYYY-MM-DD)
    };
  }

// countinuing the work of the function above (adding the : title, price) 
  Map<String, dynamic> toJson() {
    final int? parsedBookId = int.tryParse(bookId.trim());
    return {
      'book_id': parsedBookId ?? bookId,
      'title': title,
      'quantity': quantity,
      'price': price,
      'return_date': _formatDateOnly(returnDate),
    };
  }

// Returns a new [CartItemModel] instance with the specified fields replaced,
// keeping existing values for any omitted (null) parameters.
// Useful for immutable state updates (e.g., changing quantity or returnDate
// in a Provider) without mutating the original object.
  CartItemModel copyWith({
    String? bookId,
    String? title,
    int? quantity,
    double? price,
    DateTime? returnDate,
  }) {
    return CartItemModel(
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      returnDate: returnDate ?? this.returnDate,
    );
  }

// Safely converts a dynamic value into a `Map<String, dynamic>`.
// Handles already-typed maps as well as untyped/linked maps from JSON,
// returning `null` if the value is not a map
  static Map<String, dynamic>? _asStringKeyMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

//formats a [DateTime] into an ISO date-only string ("YYYY-MM-DD")
//zer-padded month and day values for backend date validation
  static String _formatDateOnly(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
  
// parses an int from int, num, strin values
//falling back to [fallback] if parsing fail or the value is null
  static int _parseInt(dynamic value, {required int fallback}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? fallback;
    return fallback;
  }

// parses a duoble from double, num, string values
//falling back to [fallback] if parsing fail or the value is null
  static double _parseDouble(dynamic value, {required double fallback}) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim()) ?? fallback;
    return fallback;
  }

//Parses a date from a [DateTime] or ISO string, defaulting to 7 days
//from now if missing or invalid so deserialization does not crash
  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value.trim()) ??
          DateTime.now().add(const Duration(days: 7));
    }
    return DateTime.now().add(const Duration(days: 7));
  }
}