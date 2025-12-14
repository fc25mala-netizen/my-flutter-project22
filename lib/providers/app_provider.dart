import 'package:flutter/material.dart';

// ئەم کڵاسە بەرپرسە لە گۆڕینی پەڕەکان لە نێوان (کاشێر، کۆگا، کڕین...)
class AppProvider extends ChangeNotifier {
  // 0 = POS (کاشێر - سەرەتا ئەمە دەکرێتەوە)
  int _currentIndex = 0;

  int get currentIndex => _currentIndex;

  // فەنکشن بۆ گۆڕینی پەڕە
  void changePage(int index) {
    _currentIndex = index;
    notifyListeners(); // ئاگادارکردنەوەی شاشەکە بۆ نوێبوونەوە
  }

  // ناوی پەڕەی ئێستا (بۆ ئەوەی لە سەرەوەی شاشە بنووسرێت)
  String get currentTitle {
    switch (_currentIndex) {
      case 0:
        return "بەشی کاشێر (POS)";
      case 1:
        return "بەڕێوەبردنی کۆگا";
      case 2:
        return "بەشی کڕین";
      case 3:
        return "ژمێریاری و ڕاپۆرت";
      case 4:
        return "گواستنەوەی دەرمان";
      case 5:
        return "ڕێکخستنەکان";
      default:
        return "";
    }
  }
}
