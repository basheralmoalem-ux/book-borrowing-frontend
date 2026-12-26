import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../data/mock_books.dart';
import '../models/book_model.dart';
import '../widgets/book_card.dart';
import 'book_details_screen.dart';

class CategoriesScreen extends StatefulWidget {
  final List<BookModel>? books;
  final List<String>? categories;

  const CategoriesScreen({super.key, this.books, this.categories});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late String _selectedCategory;

  List<BookModel> get _allBooks => widget.books ?? mockBooks;

  List<String> get _allCategories {
    final cats = widget.categories ?? mockCategories;
    if (cats.contains('الكل')) return cats;
    return ['الكل', ...cats];
  }

  List<BookModel> get _filteredBooks {
    if (_selectedCategory == 'الكل') return _allBooks;
    return _allBooks
        .where((book) => book.category == _selectedCategory)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _selectedCategory = _allCategories.first;
  }

  int _countForCategory(String category) {
    if (category == 'الكل') return _allBooks.length;
    return _allBooks.where((book) => book.category == category).length;
  }

  void _openBookDetails(BookModel book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookDetailsScreen(
          book: book,
          onToggleFavorite: () => setState(() {}),
        ),
      ),
    );
  }

  void _handleBorrow(BookModel book) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم إرسال طلب استعارة كتاب "${book.title}"'),
        backgroundColor: AppTheme.primaryGreen,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredBooks;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('التصنيفات')),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // شريط التصنيفات الأفقي مع عدد الكتب في كل تصنيف
            SizedBox(
              height: 56,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: _allCategories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = _allCategories[index];
                  final isSelected = category == _selectedCategory;
                  final count = _countForCategory(category);

                  return ChoiceChip(
                    label: Text('$category ($count)'),
                    selected: isSelected,
                    selectedColor: AppTheme.primaryGreen,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) {
                      setState(() => _selectedCategory = category);
                    },
                  );
                },
              ),
            ),

            // عدد النتائج المعروضة
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Text(
                'عدد الكتب: ${filtered.length}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            // شبكة الكتب التابعة للتصنيف المختار
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        'لا توجد كتب في هذا التصنيف حالياً',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: Colors.grey.shade600),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.62,
                          ),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final book = filtered[index];
                        return BookCard(
                          book: book,
                          onTap: () => _openBookDetails(book),
                          onToggleFavorite: () {
                            setState(() {
                              book.isFavorite = !book.isFavorite;
                            });
                          },
                          onBorrow: () => _handleBorrow(book),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
