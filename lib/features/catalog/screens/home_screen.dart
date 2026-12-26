import 'package:flutter/material.dart';
import '../data/mock_books.dart';
import '../models/book_model.dart';
import '../widgets/book_card.dart';
import 'book_details_screen.dart';
import 'favorites_screen.dart';
import 'categories_screen.dart';
import '../../orders/presentation/screens/cart_checkout_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'الكل';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  List<BookModel> get _filteredBooks {
    return mockBooks.where((book) {
      final matchesCategory =
          _selectedCategory == 'الكل' || book.category == _selectedCategory;
      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch =
          q.isEmpty ||
          book.title.toLowerCase().contains(q) ||
          book.author.toLowerCase().contains(q) ||
          book.category.toLowerCase().contains(q);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _toggleFavorite(BookModel book) {
    setState(() {
      book.isFavorite = !book.isFavorite;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final books = _filteredBooks;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Row(
            children: [
              Icon(Icons.menu_book, color: Colors.green),
              SizedBox(width: 8),
              Text('مكتبتي', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'السلة وإتمام الطلب',
              icon: const Icon(Icons.shopping_cart_checkout),
              onPressed: () {
              Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const CartCheckoutScreen(),
              ),
            );
          },
        ),


           IconButton(
              icon: const Icon(Icons.category_outlined),
              tooltip: 'التصنيفات',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CategoriesScreen()),
                );
              },
            ),

            IconButton(
              icon: const Icon(Icons.favorite_outline),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FavoritesScreen(
                      allBooks: mockBooks,
                      onToggleFavorite: _toggleFavorite,
                    ),
                  ),
                ).then((_) => setState(() {}));
              },
            ),

            /*     IconButton(
              icon: const Icon(Icons.notifications_none),
              onPressed: () {
                },
            ),
         */
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // شريط البحث
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'ابحث عن كتاب، مؤلف، أو تصنيف...',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Colors.grey,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // شريط التصنيفات الأفقي
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: mockCategories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = mockCategories[index];
                    final isSelected = category == _selectedCategory;
                    return ChoiceChip(
                      label: Text(
                        category,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: Colors.green,
                      backgroundColor: Theme.of(context).cardColor,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = category),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // عنوان القسم
              const Text(
                'الكتب المتاحة للاستعارة',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),

              // شبكة الكتب
              Expanded(
                child: books.isEmpty
                    ? const Center(
                        child: Text(
                          'لا توجد كتب مطابقة للبحث حالياً',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 15,
                          ),
                        ),
                      )
                    : GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.8,
                              crossAxisSpacing: 6,
                              mainAxisSpacing: 6,
                            ),
                        itemCount: books.length,
                        itemBuilder: (context, index) {
                          final book = books[index];
                          return BookCard(
                            book: book,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BookDetailsScreen(
                                    book: book,
                                    onToggleFavorite: () =>
                                        _toggleFavorite(book),
                                  ),
                                ),
                              ).then((_) => setState(() {}));
                            },
                            onBorrow: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'تمت إضافة "${book.title}" إلى سلة الاستعارة',
                                  ),
                                ),
                              );
                            },
                            onToggleFavorite: () => _toggleFavorite(book),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
