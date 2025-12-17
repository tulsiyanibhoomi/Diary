import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FontProvider with ChangeNotifier {
  String _selectedFont = 'Roboto';

  String get selectedFont => _selectedFont;

  FontProvider() {
    _loadFont();
  }

  void _loadFont() async {
    final prefs = await SharedPreferences.getInstance();
    _selectedFont = prefs.getString('selected_font') ?? 'Roboto';
    notifyListeners();
  }

  void setFont(String font) async {
    _selectedFont = font;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_font', font);
  }
}