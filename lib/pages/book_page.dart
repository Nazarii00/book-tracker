import 'package:flutter/material.dart';
import 'package:book_tracker/models/book.dart';
import 'package:book_tracker/pages/notes_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:book_tracker/providers/books_provider.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:book_tracker/repositories/storage_repository.dart';
import 'package:book_tracker/widgets/rating_stars.dart';
import 'dart:io';

class BookPage extends StatefulWidget {
  final Book? book;
  const BookPage({super.key, this.book});

  @override
  State<BookPage> createState() => _BookPageState();
}

class _BookPageState extends State<BookPage> {
  late TextEditingController titleController;
  late TextEditingController authorController;
  late TextEditingController genreController;
  late TextEditingController yearController;
  late TextEditingController pageCountController;

  double readingProgress = 0.0;
  File? _selectedCoverFile;
  String? _cachedCoverUrl;

  final _formKey = GlobalKey<FormState>();
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.book?.title ?? '');
    authorController = TextEditingController(text: widget.book?.author ?? '');
    genreController = TextEditingController(text: widget.book?.genre ?? '');
    yearController = TextEditingController(text: widget.book?.year?.toString() ?? '');
    pageCountController = TextEditingController(text: widget.book?.pageCount?.toString() ?? '');
    readingProgress = widget.book?.progress ?? 0.0;
  }

  Widget _buildTextField(
      String label,
      TextEditingController controller, {
        TextInputType? keyboardType,
        String? Function(String?)? validator,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 18, color: Colors.black),
          validator: validator,
          decoration: InputDecoration(
            isDense: true,
            visualDensity: const VisualDensity(vertical: -2),
            contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.black87),
            ),
          ),
        ),
      ],
    );
  }

  ImageProvider _coverImageProvider() {
    if (_selectedCoverFile != null) return FileImage(_selectedCoverFile!);
    if (_cachedCoverUrl != null) return NetworkImage(_cachedCoverUrl!);
    return const AssetImage('assets/images/book-placeholder.png');
  }

  Widget _buildCover() {
    if (_cachedCoverUrl == null && widget.book != null) {
      context.read<BooksProvider>().getBookCoverUrl(widget.book!).then((url) {
        if (url != null && mounted) {
          setState(() {
            _cachedCoverUrl = url;
          });
        }
      });
    }
    return _coverContainer(_coverImageProvider());
  }

  Widget _coverContainer(ImageProvider image) {
    return Container(
      width: 135,
      height: 200,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: image,
          fit: BoxFit.cover,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  void _saveBook() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not logged in')),
      );
      return;
    }

    try {
      String? coverFileName = widget.book?.coverFileName;

      if (_selectedCoverFile != null) {
        final storageRepo = StorageRepository();
        coverFileName = await storageRepo.uploadBookCover(user.id, _selectedCoverFile!.path);
      }

      if (widget.book != null) {
        final updatedBook = BookUpsert(
          id: widget.book!.id,
          userId: widget.book!.userId,
          title: titleController.text,
          author: authorController.text,
          genre: genreController.text,
          year: int.tryParse(yearController.text),
          pageCount: int.tryParse(pageCountController.text),
          coverFileName: coverFileName,
          status: widget.book!.status,
          rating: widget.book!.rating,
          progress: widget.book!.progress,
        );

        await context.read<BooksProvider>().upsertBook(updatedBook);
      } else {

        final newBook = BookUpsert(
          userId: user.id,
          title: titleController.text,
          author: authorController.text,
          genre: genreController.text,
          coverFileName: coverFileName,
          year: int.tryParse(yearController.text),
          pageCount: int.tryParse(pageCountController.text),
          status: 'planned',
        );

        await context.read<BooksProvider>().upsertBook(newBook);
      }

      Navigator.pop(context);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save book: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book == null ? "New Book" : "Book Details"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: BackButton(),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCover(),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(widget.book?.title ?? 'New Book', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 30, height: 1)),
                      Text(widget.book?.author ?? 'Unknown Author', style: TextStyle(color: Colors.grey[700], fontSize: 20, fontWeight: FontWeight.bold, height: 1)),
                      Text(widget.book?.genre ?? '', style: TextStyle(color: Colors.grey[600], fontSize: 24, fontWeight: FontWeight.bold, height: 1)),
                      Text(widget.book?.year != null ? widget.book!.year.toString() : '', style: TextStyle(color: Colors.grey[600], fontSize: 24, fontWeight: FontWeight.bold, height: 1)),
                      SizedBox(height: 20),
                      Text("Reading", style: TextStyle(color: Colors.red, fontSize: 25, fontWeight: FontWeight.bold, height: 0)),
                      RatingStars(book: widget.book),
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              minHeight: 12,
                              value: readingProgress,
                              backgroundColor: Colors.grey[300],
                              color: Colors.orange,
                            ),
                          ),
                          Text(
                            "${(readingProgress * 100).toInt()}%",
                            style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(context).colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.delete_forever),
                      onPressed: () async {
                        if (widget.book != null) {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Text('Видалити книгу?'),
                              content: Text('Ця дія не може бути скасована.'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  style: TextButton.styleFrom(
                                    backgroundColor: Colors.orange,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  ),
                                  child: Text('Скасувати'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  style: TextButton.styleFrom(
                                    backgroundColor: Colors.orange,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  ),
                                  child: Text('Видалити'),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await context.read<BooksProvider>().removeBook(widget.book!.id);
                            Navigator.pop(context);
                          }
                        }
                      },
                      iconSize: 40,
                      padding: EdgeInsets.zero,
                    ),
                    IconButton(
                      icon: Icon(Icons.add_photo_alternate),
                      onPressed: () async {
                        final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                        if (image == null) return;

                        setState(() {
                          _selectedCoverFile = File(image.path);
                        });
                      },
                      iconSize: 40,
                      padding: EdgeInsets.zero,
                    )
                  ],
                ),
              ],
            ),
            SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(
                  width: 120,
                  height: 35,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      "Read",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                SizedBox(
                  width: 120,
                  height: 35,
                  child: ElevatedButton(
                    onPressed: widget.book != null
                        ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => NotesPage(
                            bookTitle: widget.book!.title,
                            bookId: widget.book!.id,
                          ),
                        ),
                      );
                    } : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      "Add Note",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),

            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "Complex",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "Foresight",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    "+",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            Text("Info", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 30)),

            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTextField(
                    "Title",
                    titleController,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Назва не може бути порожньою';
                      return null;
                    },
                  ),
                  SizedBox(height: 6),
                  _buildTextField(
                    "Author",
                    authorController,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Автор не може бути порожнім';
                      return null;
                    },
                  ),
                  SizedBox(height: 6),
                  _buildTextField(
                    "Genre",
                    genreController,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Жанр не може бути порожнім';
                      return null;
                    },
                  ),
                  SizedBox(height: 6),
                  _buildTextField(
                    "Year",
                    yearController,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Рік не може бути порожнім';
                      final number = int.tryParse(value);
                      if (number == null) return 'Рік має бути числом';
                      if (number <= 0) return 'Рік має бути більше 0';
                      return null;
                    },
                  ),
                  SizedBox(height: 6),
                  _buildTextField(
                    "Page count",
                    pageCountController,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Кількість сторінок не може бути порожньою';
                      final number = int.tryParse(value);
                      if (number == null) return 'Кількість сторінок має бути числом';
                      if (number <= 0) return 'Кількість сторінок має бути більше 0';
                      return null;
                    },
                  ),
                ],
              )
            ),

            SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 220,
                  height: 40,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      "IMPORT FROM FILE",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                SizedBox(
                  width: 120,
                  height: 40,
                  child: ElevatedButton(
                    onPressed: _saveBook,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      "SAVE",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


