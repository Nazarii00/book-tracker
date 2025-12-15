
class Note {
  final String id;
  final String bookId;
  final String title;
  final String text;
  final String type; // 'general', 'page', 'quote'
  final int? pageNumber;
  final String? quoteReference;
  final DateTime createdAt;
  final DateTime updatedAt;

  Note({
    required this.id,
    required this.bookId,
    required this.title,
    required this.text,
    required this.type,
    this.pageNumber,
    this.quoteReference,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      bookId: map['book_id'],
      title: map['title'],
      text: map['text'],
      type: map['type'],
      pageNumber: map['page_number'],
      quoteReference: map['quote_reference'],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'book_id': bookId,
      'title': title,
      'text': text,
      'type': type,
      'page_number': pageNumber,
      'quote_reference': quoteReference,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class NoteUpsert {
  final String? id;
  final String bookId;
  final String title;
  final String text;
  final String type;
  final int? pageNumber;
  final String? quoteReference;

  NoteUpsert({
    this.id,
    required this.bookId,
    required this.title,
    required this.text,
    this.type = 'general',
    this.pageNumber,
    this.quoteReference,
  });

  Map<String, dynamic> toMap() {
    final map = {
      'book_id': bookId,
      'title': title,
      'text': text,
      'type': type,
      'page_number': pageNumber,
      'quote_reference': quoteReference,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }
}