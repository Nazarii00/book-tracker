import 'package:flutter/material.dart';
import 'package:book_tracker/pages/book_page.dart';
import 'package:book_tracker/models/book.dart';
import 'package:book_tracker/providers/books_provider.dart';
import 'package:book_tracker/widgets/rating_slider.dart';
import 'package:book_tracker/widgets/dropdown_multi_select.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.title});
  final String title;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<BooksProvider>(context, listen: false);
      final userId = Supabase.instance.client.auth.currentUser!.id;
      provider.loadBooks(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BooksProvider>(context);

    return Stack(
      children: [

        Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).size.height * 0.01,
            left: 10,
            right: 10,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 60),
              Text(widget.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  )),
              const SizedBox(height: 10),
              Expanded(
                child: BooksGrid(),
              ),
            ],
          ),
        ),

        Positioned(
          top: MediaQuery.of(context).size.height * 0.01,
          left: 10,
          right: 10,
          child: SearchBar(
            onSearchChanged: (value) {
              provider.setSearchQuery(value);
            },
          ),
        ),
      ],
    );
  }
}

class SearchBar extends StatefulWidget {
  final Function(String)? onSearchChanged;
  const SearchBar({super.key, this.onSearchChanged});

  @override
  State<SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<SearchBar> with SingleTickerProviderStateMixin {
  bool isMenuOpen = false;
  String searchValue = '';

  final Map<String, Set<String>> selectedSubItems = {
    'Author': <String>{},
    'Genre': <String>{},
  };

  final Map<String, double> selectedSliderValues = {
    'Rating': 0.0,
  };

  void _toggleMenu() {
    setState(() {
      isMenuOpen = !isMenuOpen;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return SizedBox(
      height: isMenuOpen ? 350 : 50,
      child: Stack(
        children: [
          Container(
            height: 50,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                IconButton(
                  iconSize: 28,
                  icon: AnimatedRotation(
                    turns: isMenuOpen ? 0.25 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: Icon(
                      Icons.menu,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                  onPressed: _toggleMenu,
                ),
                Expanded(
                  child: TextField(
                    onChanged: (value) {
                      widget.onSearchChanged?.call(value);
                      setState(() {
                        searchValue = value;
                      });
                    },
                    textAlignVertical: TextAlignVertical.center,
                    decoration: const InputDecoration(
                      hintText: 'Search books...',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.search, color: Theme.of(context).colorScheme.secondary),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          if (isMenuOpen)
            Positioned(
              top: 50,
              left: 0,
              child: DropdownMenu(
                width: screenWidth / 2,
                searchValue: searchValue,
                selectedSubItems: selectedSubItems,
                selectedSliderValues: selectedSliderValues,
                onApply: () {
                  Provider.of<BooksProvider>(context, listen: false)
                      .applyFilters(selectedSubItems, selectedSliderValues);
                  _toggleMenu();
                },
                onItemToggle: () {
                  setState(() {});
                },
              ),
            ),
        ],
      ),
    );
  }
}

class DropdownMenu extends StatelessWidget {
  final double width;
  final String searchValue;
  final Map<String, Set<String>> selectedSubItems;
  final Map<String, double> selectedSliderValues;
  final VoidCallback onApply;
  final VoidCallback onItemToggle;

  const DropdownMenu({
    super.key,
    required this.width,
    required this.searchValue,
    required this.selectedSubItems,
    required this.selectedSliderValues,
    required this.onApply,
    required this.onItemToggle,
  });

  @override
  Widget build(BuildContext context) {
    final booksProvider = Provider.of<BooksProvider>(context);

    final Map<String, List<String>> subItems = {
      'Author': booksProvider.uniqueAuthors,
      'Genre': booksProvider.uniqueGenres,
    };

    return Material(
      color: const Color(0xFFEBE7E1),
      elevation: 4,
      borderRadius: BorderRadius.circular(5),
      child: Container(
        width: width,
        constraints: const BoxConstraints(maxHeight: 250),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(8),
                shrinkWrap: true,
                children: [
                  ...subItems.keys.map((item) {
                    final filtered = subItems[item]!
                        .where((sub) => sub.toLowerCase().contains(searchValue.toLowerCase()))
                        .toList();

                    return DropdownItem(
                      item: item,
                      subItems: filtered,
                      selectedSubItems: selectedSubItems,
                      selectedSliderValues: selectedSliderValues,
                      onToggle: onItemToggle,
                      isSlider: false,
                    );
                  }).toList(),

                  DropdownItem(
                    item: 'Rating',
                    subItems: const [],
                    selectedSubItems: selectedSubItems,
                    selectedSliderValues: selectedSliderValues,
                    onToggle: onItemToggle,
                    isSlider: true,
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Provider.of<BooksProvider>(context, listen: false)
                        .applyFilters(selectedSubItems, selectedSliderValues);
                    onApply();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  child: const Text("Apply"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DropdownItem extends StatefulWidget {
  final String item;
  final List<String> subItems;
  final Map<String, Set<String>> selectedSubItems;
  final Map<String, double> selectedSliderValues;
  final VoidCallback onToggle;
  final bool isSlider;

  const DropdownItem({
    super.key,
    required this.item,
    required this.subItems,
    required this.selectedSubItems,
    required this.selectedSliderValues,
    required this.onToggle,
    this.isSlider = false,
  });

  @override
  State<DropdownItem> createState() => _DropdownItemState();
}

class _DropdownItemState extends State<DropdownItem> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(5),
        color: const Color(0xFFEBE7E1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => isExpanded = !isExpanded),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.item,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Icon(
                  isExpanded ? Icons.expand_less : Icons.expand_more,
                  size: 20,
                ),
              ],
            ),
          ),
          if (isExpanded)
            widget.isSlider
                ? DropdownSliderItem(
              currentValue: widget.selectedSliderValues[widget.item] ?? 0.0,
              onChanged: (newValue) {
                setState(() {
                  widget.selectedSliderValues[widget.item] = newValue;
                  widget.onToggle();
                });
              },
            )
                : DropdownMultiSelectList(
              subItems: widget.subItems,
              selectedSet: widget.selectedSubItems[widget.item] ?? <String>{},
              onChanged: (updated) {
                setState(() {
                  widget.selectedSubItems[widget.item] = updated;
                  widget.onToggle();
                });
              },
            ),
        ],
      ),
    );
  }
}

class BookCard extends StatefulWidget {
  final Book book;
  const BookCard({super.key, required this.book});

  @override
  State<BookCard> createState() => _BookCardState();
}

class _BookCardState extends State<BookCard> {
  late double rating;

  @override
  void initState() {
    super.initState();
    rating = widget.book.rating ?? 0.0;
  }

  void updateRating(double newRating) {
    setState(() {
      rating = newRating;
    });
  }

  void _openBookPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookPage(book: widget.book),
      ),
    );
  }

  Widget _buildCover(BuildContext context) {
    final coverUrl = context.watch<BooksProvider>().getCachedCoverUrl(widget.book.id);
    return Expanded(
      flex: 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: coverUrl != null
            ? Image.network(
          coverUrl,
          width: double.infinity,
          fit: BoxFit.cover,
        )
            : _buildPlaceholderCover(),
      ),
    );
  }

  Widget _buildPlaceholderCover() {
    return Image.asset(
      'assets/images/book-placeholder.png',
      width: double.infinity,
      fit: BoxFit.cover,
    );
  }

  Widget _buildInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle(),
          _buildAuthor(),
          const SizedBox(height: 4),
          _buildProgress(),
          const SizedBox(height: 4),
          _buildRatingStars(),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      widget.book.title,
      style: const TextStyle(fontWeight: FontWeight.bold),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildAuthor() {
    return Text(
      widget.book.author,
      style: const TextStyle(color: Colors.grey),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildProgress() {
    return LinearProgressIndicator(
      value: widget.book.progress ?? 0.0,
      backgroundColor: Colors.grey[300],
      color: Colors.orange,
    );
  }

  Widget _buildRatingStars() {
    final updatedBook = context.watch<BooksProvider>().books.firstWhere(
          (b) => b.id == widget.book.id,
      orElse: () => widget.book,
    );
    final rating = updatedBook.rating ?? 0.0;

    return Row(
      children: List.generate(5, (index) {
        if (rating >= index + 1) {
          return const Icon(Icons.star, color: Colors.amber, size: 16);
        } else if (rating > index && rating < index + 1) {
          return const Icon(Icons.star_half, color: Colors.amber, size: 16);
        } else {
          return const Icon(Icons.star_border, color: Colors.amber, size: 16);
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: _openBookPage,
      child: Card(
        elevation: 0,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCover(context),
            const SizedBox(height: 8),
            _buildInfo(),
          ],
        ),
      ),
    );
  }
}

class BooksGrid extends StatelessWidget {
  const BooksGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BooksProvider>(
      builder: (context, provider, child) {
        if (provider.state == BooksState.loading) {
          return const Center(child: CircularProgressIndicator());
        } else if (provider.state == BooksState.error) {
          return Center(child: Text('${provider.errorMessage}'));
        } else if (provider.state == BooksState.loaded) {
          return GridView.builder(
            padding: EdgeInsets.zero,
            itemCount: provider.books.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 5,
              crossAxisSpacing: 5,
              childAspectRatio: 0.5,
            ),
            itemBuilder: (context, index) {
              return BookCard(book: provider.books[index]);
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}