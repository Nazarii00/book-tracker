import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:book_tracker/providers/books_provider.dart';
import 'package:book_tracker/models/book.dart';

class RatingStars extends StatefulWidget {
  final Book? book;
  final double size;

  const RatingStars({
    super.key,
    this.book,
    this.size = 30,
  });

  @override
  State<RatingStars> createState() => _RatingStarsState();
}

class _RatingStarsState extends State<RatingStars> {
  double? _tempRating;

  @override
  Widget build(BuildContext context) {
    final book = widget.book;

    if (book == null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          5,
              (_) => Icon(Icons.star_border, color: Colors.yellow[700], size: widget.size),
        ),
      );
    }

    final rating = _tempRating ?? book.rating ?? 0.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        IconData iconData;
        double starValue = index + 1;

        if (rating >= starValue) {
          iconData = Icons.star;
        } else if (rating >= starValue - 0.5) {
          iconData = Icons.star_half;
        } else {
          iconData = Icons.star_border;
        }

        return GestureDetector(
          onTapDown: (details) {
            final box = context.findRenderObject() as RenderBox;
            final localPosition = box.globalToLocal(details.globalPosition);
            final dx = localPosition.dx - index * widget.size;
            double newRating = index + 1.0;
            if (dx < widget.size / 2) {
              newRating -= 0.5;
            }

            setState(() {
              _tempRating = newRating;
            });

            context.read<BooksProvider>().upsertBook(
              BookUpsert(
                id: book.id,
                userId: book.userId,
                title: book.title,
                author: book.author,
                genre: book.genre,
                year: book.year,
                pageCount: book.pageCount,
                coverFileName: book.coverFileName,
                status: book.status,
                rating: newRating,
                progress: book.progress,
              ),
            );
          },
          child: Icon(
            iconData,
            color: Colors.yellow[700],
            size: widget.size,
          ),
        );
      }),
    );
  }
}
