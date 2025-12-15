

class Book {
  final String id;
  final String userId;
  final String title;
  final String author;
  final String? genre;
  final int? year;
  final int? pageCount;
  final String? coverFileName;
  final String status;
  final double? rating;
  final double? progress;
  final DateTime createdAt;
  final DateTime updatedAt;

  Book({
    required this.id,
    required this.userId,
    required this.title,
    required this.author,
    this.genre,
    this.year,
    this.pageCount,
    this.coverFileName,
    required this.status,
    this.rating,
    this.progress,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'],
      userId: map['user_id'],
      title: map['title'],
      author: map['author'],
      genre: map['genre'],
      year: map['year'],
      pageCount: map['page_count'],
      coverFileName: map['cover_url'],
      status: map['status'],
      rating: map['rating']?.toDouble(),
      progress: map['progress']?.toDouble(),
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'author': author,
      'genre': genre,
      'year': year,
      'page_count': pageCount,
      'cover_url': coverFileName,
      'status': status,
      'rating': rating,
      'progress': progress,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Book copyWith({
    String? id,
    String? userId,
    String? title,
    String? author,
    String? genre,
    int? year,
    int? pageCount,
    String? coverFileName,
    String? status,
    double? rating,
    double? progress,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Book(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      author: author ?? this.author,
      genre: genre ?? this.genre,
      year: year ?? this.year,
      pageCount: pageCount ?? this.pageCount,
      coverFileName: coverFileName ?? this.coverFileName,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      progress: progress ?? this.progress,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class BookUpsert {
  final String? id;
  final String userId;
  final String title;
  final String author;
  final String? genre;
  final int? year;
  final int? pageCount;
  final String? coverFileName;
  final String status;
  final double? rating;
  final double? progress;

  BookUpsert({
    this.id,
    required this.userId,
    required this.title,
    required this.author,
    this.genre,
    this.year,
    this.pageCount,
    this.coverFileName,
    required this.status,
    this.rating,
    this.progress,
  });

  Map<String, dynamic> toMap() {
    final map = {
      'user_id': userId,
      'title': title,
      'author': author,
      'genre': genre,
      'year': year,
      'page_count': pageCount,
      'cover_url': coverFileName,
      'status': status,
      'rating': rating,
      'progress': progress,
    };
    if (id != null) map['id'] = id;
    return map;
  }
}