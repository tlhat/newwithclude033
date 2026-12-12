import 'package:flutter/material.dart';
import 'package:haneen_kids_vod/core/entitlements/entitlements.dart';
import 'package:haneen_kids_vod/features/brain_games/screens/extra_games.dart';
import 'package:haneen_kids_vod/features/exercises/game_catalog.dart';

/// Every card in the games hub, in the order the hub shows it: the built-in
/// games first, then the JSON exercise games, then the widget games.
///
/// The subscription tab counts the paid games from this same list, so the
/// number it shows can never drift from what the hub actually locks.
List<Map<String, dynamic>> buildGamesMeta() {
  return <Map<String, dynamic>>[
    {
      'title': 'مرسم الآداب (١٠٠ لوحة)',
      'icon': '🎨',
      'skill': '١٠٠ لوحة رسم وتلوين لتعلم الآداب والأخلاق',
      'color': const Color(0xFF10B981),
    },
    {
      'title': 'قوة الملاحظة (١٠٠ مرحلة)',
      'icon': '🔍',
      'skill': '١٠٠ مرحلة لتصنيف الأشكال واكتشاف المختلف',
      'color': const Color(0xFFEC4899),
    },
    {
      'title': 'الألغاز والمنطق (١٠٠ لغز)',
      'icon': '🧩',
      'skill': '١٠٠ لغز لاستنتاج الأنماط والتسلسل المنطقي',
      'color': const Color(0xFFF59E0B),
    },
    {
      'title': 'الذاكرة البصرية (١٠٠ مرحلة)',
      'icon': '🃏',
      'skill': '١٠٠ مستوى متدرج لتقوية الذاكرة والتركيز',
      'color': const Color(0xFF14B8A6),
    },
    {
      'title': 'الحساب والجمع (١٠٠ مرحلة)',
      'icon': '🔢',
      'skill': '١٠٠ مسألة عدّ وجمع بصري لتنمية الذكاء الرياضي',
      'color': const Color(0xFF38BDF8),
    },
    {
      'title': 'الحروف والكلمات (١٠٠ مرحلة)',
      'icon': '🔤',
      'skill': '١٠٠ تحدٍ للذكاء اللغوي ومخارج الحروف العربية',
      'color': const Color(0xFFA855F7),
    },
    {
      'title': 'مطابقة الصور والكلمات',
      'icon': '🖼️',
      'skill': 'اختر الصورة الصحيحة التي تطابق الكلمة والوصف',
      'color': const Color(0xFF06B6D4),
    },
    {
      'title': 'لعبة التصنيف الذكي',
      'icon': '🗂️',
      'skill': 'صنّف الحيوانات والفواكه ووسائل النقل في مجموعاتها',
      'color': const Color(0xFF10B981),
    },
    {
      'title': 'أصوات الحيوانات والبيئة',
      'icon': '🔊',
      'skill': 'تعرّف على صاحب الصوت وبيئته الطبيعية',
      'color': const Color(0xFFF97316),
    },
    {
      'title': 'الترتيب والتسلسل المنطقي',
      'icon': '🪜',
      'skill': 'رتّب خطوات العادات اليومية بترتيبها الصحيح',
      'color': const Color(0xFFEC4899),
    },
    {
      'title': 'تتبّع الحروف',
      'icon': '✏️',
      'skill': 'امشي بصباعك على الحرف',
      'color': const Color(0xFF10B981),
    },
    {
      'title': 'عدّ وجمّع بالصور',
      'icon': '🍎',
      'skill': 'عُد الصور واجمع',
      'color': const Color(0xFFF59E0B),
    },
    {
      'title': 'رتّب الأشكال والألوان',
      'icon': '🔷',
      'skill': 'حط كل شكل في مكانه',
      'color': const Color(0xFF3B82F6),
    },
    {
      'title': 'ارسم خيالك',
      'icon': '🖍️',
      'skill': 'ارسم اللي في خيالك',
      'color': const Color(0xFFEC4899),
    },
    {
      'title': 'تمارين متنوعة',
      'icon': '🧠',
      'skill': 'اختيار وأرقام وترتيب وتوصيل وتصنيف',
      'color': const Color(0xFF8B5CF6),
    },
    for (final ExerciseGameDef g in kExerciseGames)
      {
        'title': g.title,
        'icon': g.icon,
        'skill': g.hint,
        'color': Color(g.color),
      },
    for (final WidgetGameDef g in kWidgetGames)
      {
        'title': g.title,
        'icon': g.icon,
        'skill': g.hint,
        'color': Color(g.color),
      },
  ];
}

/// How many games the subscription opens: every hub card after the free
/// ones, read from [buildGamesMeta].
int paidBrainGameCount() =>
    buildGamesMeta().length - Entitlements.freeGameCount;
