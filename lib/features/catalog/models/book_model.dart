class BookModel {
  final String id;
  final String title;
  final String author;
  final String category;
  final double price;
  final int availableQuantity;
  final double rating;
  final String description;
  final String coverUrl;
  bool isFavorite;

  BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.price,
    required this.availableQuantity,
    required this.rating,
    required this.description,
    required this.coverUrl,
    this.isFavorite = false,
  });

  // جاهزة للربط مع الـ API لاحقاً
  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'].toString(),
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      category: json['category'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      availableQuantity: json['available_quantity'] ?? 0,
      rating: (json['rating'] ?? 4.5).toDouble(),
      description: json['description'] ?? '',
      coverUrl: json['cover_url'] ?? '',
      isFavorite: json['is_favorite'] ?? false,
    );
  }

  bool get isAvailable => availableQuantity > 0;
}
