import 'package:flutter/material.dart';
import 'package:book_tracker/models/author.dart';
import 'package:book_tracker/models/book.dart';

class AnalyticsProvider extends ChangeNotifier {


  double _averageRating = 0.0;
  List<AuthorData> _topAuthors = [];

  double get averageRating => _averageRating;
  List<AuthorData> get topAuthors => List.unmodifiable(_topAuthors);


  void rebuildFromBooks(List<Book> books) {
    _calculateAverageRating(books);
    _calculateTopAuthors(books);
    notifyListeners();
  }

  void _calculateAverageRating(List<Book> books) {
    final ratedBooks = books.where((b) => b.rating != null).toList();

    if (ratedBooks.isEmpty) {
      _averageRating = 0.0;
      return;
    }

    final sum = ratedBooks.fold<double>(
      0.0,
          (prev, b) => prev + (b.rating ?? 0),
    );

    _averageRating = sum / ratedBooks.length;
  }

  void _calculateTopAuthors(List<Book> books) {
    final Map<String, int> authorCount = {};

    for (final book in books) {
      authorCount[book.author] =
          (authorCount[book.author] ?? 0) + 1;
    }

    _topAuthors = authorCount.entries
        .map((e) => AuthorData(e.key, e.value))
        .toList()
      ..sort((a, b) => b.books.compareTo(a.books));
  }
}


