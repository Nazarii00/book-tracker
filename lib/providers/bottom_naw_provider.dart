import 'package:flutter/material.dart';

class BottomNavProvider extends ChangeNotifier {
  int _selectedIndex = 0;
  final PageController pageController = PageController();

  final List<int> allowedIndexes;

  BottomNavProvider({required this.allowedIndexes});

  int get selectedIndex => _selectedIndex;

  void setIndex(int index) {
    if (!allowedIndexes.contains(index)) return;
    _selectedIndex = index;
    pageController.jumpToPage(index);
    notifyListeners();
  }
}
