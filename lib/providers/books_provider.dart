import 'package:flutter/material.dart';
import 'package:book_tracker/models/book.dart';
import 'package:book_tracker/repositories/book_repository.dart';
import 'package:book_tracker/repositories/storage_repository.dart';
import 'package:book_tracker/providers/analytics_provider.dart';

enum BooksState { initial, loading, loaded, error }

class BooksProvider extends ChangeNotifier {
  final AnalyticsProvider analytics;
  BooksProvider({required this.analytics});

  final BookRepository _bookRepository = BookRepository();

  List<Book> _allBooks = [];
  List<Book> _books = [];
  String _searchQuery = '';
  BooksState _state = BooksState.initial;
  String? _errorMessage;

  List<Book> get books => _books;
  BooksState get state => _state;
  String? get errorMessage => _errorMessage;

  void _updateAnalytics() {
    analytics.rebuildFromBooks(_allBooks);
  }

  Future<void> loadBooks(String userId) async {
    _state = BooksState.loading;
    notifyListeners();

    try {
      _allBooks = await _bookRepository.getUserBooks(userId);
      _books = List.from(_allBooks);
      for (var book in _allBooks) {
        if (book.coverFileName != null && book.coverFileName!.isNotEmpty) {
          final url = await StorageRepository().getBookCoverUrl(book.userId, book.coverFileName!);
          if (url != null) {
            _coverUrlCache[book.id] = url;
          }
        }
      }

      _updateAnalytics();
      _state = BooksState.loaded;
      _errorMessage = null;
    } catch (e) {
      _state = BooksState.error;
      _errorMessage = 'Помилка завантаження книг: $e';
    }

    notifyListeners();
  }

  final Map<String, String> _coverUrlCache = {};

  String? getCachedCoverUrl(String bookId) => _coverUrlCache[bookId];

  Future<String?> getBookCoverUrl(Book book) async {
    if (_coverUrlCache.containsKey(book.id)) return _coverUrlCache[book.id];

    if (book.coverFileName == null || book.coverFileName!.isEmpty) return null;

    final url = await StorageRepository().getBookCoverUrl(book.userId, book.coverFileName!);
    if (url != null) {
      _coverUrlCache[book.id] = url;
      notifyListeners();
    }
    return url;
  }

  Future<Book> upsertBook(BookUpsert book) async {
    try {
      final index = _allBooks.indexWhere((b) => b.id == book.id);
      String? oldCoverFileName;
      String? userId = book.userId;

      if (index >= 0) {
        oldCoverFileName = _allBooks[index].coverFileName;
      }

      final savedBook = await _bookRepository.upsertBook(book);

      if (index >= 0) {
        _allBooks[index] = savedBook;
      } else {
        _allBooks.add(savedBook);
      }

      if (savedBook.coverFileName != null && savedBook.coverFileName!.isNotEmpty) {
        final url = await StorageRepository().getBookCoverUrl(savedBook.userId, savedBook.coverFileName!);
        if (url != null) {
          _coverUrlCache[savedBook.id] = url;
        }
      }

      if (oldCoverFileName != null &&
          oldCoverFileName.isNotEmpty &&
          oldCoverFileName != savedBook.coverFileName) {
        await StorageRepository().deleteBookCover(userId, oldCoverFileName);
      }

      _applyFilter();
      _updateAnalytics();
      _state = BooksState.loaded;
      _errorMessage = null;

      notifyListeners();
      return savedBook;

    } catch (e) {
      _state = BooksState.error;
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateBookProgress(String bookId, double progress) async {
    try {
      if (progress < 0 || progress > 1) throw Exception('Прогрес має бути між 0 і 1');
      final index = _books.indexWhere((b) => b.id == bookId);
      if (index == -1) throw Exception('Книга не знайдена');

      final updatedBook = await _bookRepository.updateBook(
        _books[index].copyWith(progress: progress),
      );

      _books[index] = updatedBook;
      _applyFilter();
      _state = BooksState.loaded;
      _errorMessage = null;
    } catch (e) {
      _state = BooksState.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> removeBook(String bookId) async {
    try {
      final book = _allBooks.firstWhere((b) => b.id == bookId);

      if (book.coverFileName != null && book.coverFileName!.isNotEmpty) {
        await StorageRepository().deleteBookCover(book.userId, book.coverFileName!);
      }

      await _bookRepository.deleteBook(bookId);
      _allBooks.removeWhere((b) => b.id == bookId);

      _applyFilter();
      _updateAnalytics();
      _state = BooksState.loaded;
      _errorMessage = null;
    } catch (e) {
      _state = BooksState.error;
      _errorMessage = 'Помилка видалення книги: $e';
    }

    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilter();
  }

  void applyFilters(Map<String, Set<String>> selectedSubItems, Map<String, double> selectedSliderValues,)
  {
    final selectedAuthors = selectedSubItems['Author'] ?? {};
    final selectedGenres = selectedSubItems['Genre'] ?? {};
    final double ratingFilter = selectedSliderValues['Rating'] ?? 0.0;

    _applyFilter(
      selectedAuthors: selectedAuthors,
      selectedGenres: selectedGenres,
      ratingFilter: ratingFilter,
    );
  }

  void _applyFilter({Set<String>? selectedAuthors, Set<String>? selectedGenres, double? ratingFilter}) {
    var filtered = List<Book>.from(_allBooks);

    if (selectedAuthors != null && selectedAuthors.isNotEmpty) {
      filtered = filtered.where((book) => selectedAuthors.contains(book.author)).toList();
    }
    if (selectedGenres != null && selectedGenres.isNotEmpty) {
      filtered = filtered.where((book) => selectedGenres.contains(book.genre)).toList();
    }

    if (ratingFilter != null && ratingFilter > 0) {
      filtered = filtered.where((b) => (b.rating ?? 0) >= ratingFilter).toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((book) =>
          book.title.toLowerCase().contains(_searchQuery) ||
          book.author.toLowerCase().contains(_searchQuery)).toList();
    }

    _books = filtered;
    notifyListeners();
  }

  List<String> get uniqueAuthors => _allBooks.map((b) => b.author).toSet().toList();
  List<String> get uniqueGenres => _allBooks.map((b) => b.genre).whereType<String>().toSet().toList();
}
