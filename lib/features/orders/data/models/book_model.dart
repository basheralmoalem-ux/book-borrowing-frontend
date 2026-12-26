class BookModel {
  final String id;
  final String title;
  final String author;
  final int categoryId;
  final String categoryName;
  final int quantity;
  final double price;
  final String description;

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.categoryId,
    required this.categoryName,
    required this.quantity,
    required this.price,
    required this.description,
  });

  bool get isAvailable => quantity > 0; // making sure that the book is available befor moving it to cart

// create a [BookModel] from either a ditect JSON object or "data -wrapped" payload
// normalizing nested or flat category fields safely
  factory BookModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> map = _asMap(json['data']) ?? json;
    final Map<String, dynamic>? categoryMap = _asMap(map['category']);

    final dynamic rawCategoryId = map['category_id'] ?? categoryMap?['id'] ?? 0;
    final dynamic rawCategoryName = map['category_name'] ??
        categoryMap?['name'] ??
        (map['category'] is String ? map['category'] : '');

    return BookModel(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      author: (map['author'] ?? '').toString(),
      categoryId: _parseInt(rawCategoryId, fallback: 0),
      categoryName: (rawCategoryName ?? '').toString(),
      quantity: _parseInt(map['quantity'], fallback: 0),
      price: _parseDouble(map['price'], fallback: 0.0),
      description: (map['description'] ?? '').toString(),
    );
  }

// serializes the book into a JSON-compatible map for caching or debugging
// (simply returns Map<String, dynamic>)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'category_id': categoryId,
      'category': {
        'id': categoryId,
        'name': categoryName,
      },
      'quantity': quantity,
      'price': price,
      'description': description,
    };
  }

// creates a copy from [BookModel] with the fields needed
  BookModel copyWith({
    String? id,
    String? title,
    String? author,
    int? categoryId,
    String? categoryName,
    int? quantity,
    double? price,
    String? description,
  }) {
    return BookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      description: description ?? this.description,
    );
  }

// normalizes every dynamic "map" to "Map<String, dynamic>?" avoiding cast errors , returns null when fail
  static Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

// parses an int from int, num, strin values
//falling back to [fallback] if parsing fail or the value is null
  static int _parseInt(dynamic value, {required int fallback}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? fallback;
    return fallback;
  }

// parse numeric value inro nullable "double , triming string inputs"
  static double _parseDouble(dynamic value, {required double fallback}) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim()) ?? fallback;
    return fallback;
  }
}