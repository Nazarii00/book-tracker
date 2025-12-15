import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:book_tracker/widgets/custom_bottom_nav_bar.dart';
import 'package:book_tracker/pages/library_page.dart';
import 'package:book_tracker/pages/analytic_page.dart';
import 'package:book_tracker/providers/bottom_naw_provider.dart';
import 'package:book_tracker/pages/book_page.dart';
import 'package:book_tracker/pages/profile_page.dart';
import 'package:book_tracker/pages/reader_page.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<BottomNavProvider>();

    return Scaffold(
      body: SafeArea(
        child: PageView(
          controller: nav.pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: const [
            Padding(
              padding: EdgeInsets.only(top: 16),
              child: LibraryPage(title: 'Library'),
            ),
            Padding(
              padding: EdgeInsets.only(top: 16),
              child: ReaderPage(),
            ),
            Padding(
              padding: EdgeInsets.only(top: 16),
              child: AnalyticsPage(),
            ),
            Padding(
              padding: EdgeInsets.only(top: 16),
              child: ProfilePage(),
            ),
          ],
        ),
      ),

      floatingActionButton: nav.selectedIndex == 0
          ? Padding(
        padding: const EdgeInsets.only(bottom: 30),
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BookPage(
                  book: null,
                ),
              ),
            );
          },
          backgroundColor: Theme.of(context).colorScheme.primary,
          shape: const CircleBorder(),
          child: const Icon(
            Icons.add,
            size: 48,
            color: Colors.white,
          ),
        ),
      ) : null,

      bottomNavigationBar: const CustomBottomNavBar(),
    );
  }
}
