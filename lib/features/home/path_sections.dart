import 'package:flutter/material.dart';
import 'package:haneen_kids_vod/features/letters/screens/arabic_letters_section_screen.dart';
import 'package:haneen_kids_vod/features/letters/screens/english_letters_section_screen.dart';
import 'package:haneen_kids_vod/features/phrases/screens/egyptian_phrases_section_screen.dart';
import 'package:haneen_kids_vod/features/vocab/screens/vocab_section_screen.dart';

/// The five video sections that a "مساري" step can open.
///
/// The sections already exist on their own; this file only lets the daily path
/// point at them, so a step opens the real section instead of a copy of it.
class PathVideoSections {
  static const String arabicLetters = 'arabic_letters';
  static const String englishLetters = 'english_letters';
  static const String phrases = 'phrases';
  static const String madd = 'madd';
  static const String words = 'words';

  static const List<String> all = <String>[
    arabicLetters,
    englishLetters,
    phrases,
    madd,
    words,
  ];

  static const Map<String, String> titles = <String, String>{
    arabicLetters: 'حروف عربي بالفيديو',
    englishLetters: 'حروف إنجليزي بالفيديو',
    phrases: 'جمل مصرية بالفيديو',
    madd: 'المدود بالفيديو',
    words: 'كلمات بالفيديو',
  };

  static bool isKnown(String id) => titles.containsKey(id);

  /// The screen of one section, or null when the id is not one of ours.
  static Widget? screenFor(String id) {
    switch (id) {
      case arabicLetters:
        return const ArabicLettersSectionScreen();
      case englishLetters:
        return const EnglishLettersSectionScreen();
      case phrases:
        return const EgyptianPhrasesSectionScreen();
      case madd:
        return const MaddSectionScreen();
      case words:
        return const ArabicWordsSectionScreen();
    }
    return null;
  }

  /// Opens the section on top of "مساري" and returns when the child comes
  /// back. Returns false when the id is unknown.
  static Future<bool> open(BuildContext context, String id) async {
    final Widget? screen = screenFor(id);
    if (screen == null) return false;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    return true;
  }
}
