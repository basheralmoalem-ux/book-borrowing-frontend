import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../models/book_model.dart';
import '../widgets/book_card.dart';
import 'book_details_screen.dart';

class FavoritesScreen extends StatefulWidget {
  final List<BookModel> allBooks;
  final Function(BookModel) onToggleFavorite;

  const FavoritesScreen({
    super.key,
    required this.allBooks,
    required this.onToggleFavorite,
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  Widget build(BuildContext context) {
    final favoriteBooks = widget.allBooks.where((b) => b.isFavorite).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('المفضلة')),
        body: favoriteBooks.isEmpty
            ? const Center(
                child: Text(
                  'قائمة المفضلة فارغة حالياً',
                  style: TextStyle(fontSize: 16, color: AppTheme.textGrey),
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(16),
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.62,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: favoriteBooks.length,
                  itemBuilder: (context, index) {
                    final book = favoriteBooks[index];
                    return BookCard(
                      book: book,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookDetailsScreen(
                              book: book,
                              onToggleFavorite: () {
                                widget.onToggleFavorite(book);
                                setState(() {});
                              },
                            ),
                          ),
                        ).then((_) => setState(() {}));
                      },
                      onBorrow: () {},
                      onToggleFavorite: () {
                        widget.onToggleFavorite(book);
                        setState(() {});
                      },
                    );
                  },
                ),
              ),
      ),
    );
  }
}
