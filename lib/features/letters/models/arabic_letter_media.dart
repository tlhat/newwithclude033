/// The Arabic-letters video section: one clip per letter, all 28.
///
/// The clips are bundled assets (no server, no Firebase), so the section works
/// offline like the rest of the app. The letter is drawn only in the first
/// seconds of each clip and then fades out, so the player keeps the letter on
/// screen itself; nothing here depends on the picture for the letter.
class ArabicLetterVideo {
  /// The letter as it is taught on its own: أ ب ت ...
  final String letter;

  /// The letter's name in Arabic: ألف، باء، تاء ...
  final String name;

  /// File-name key, e.g. `alif` for `letter_alif_01.mp4`.
  final String key;

  /// Bundled asset path.
  final String assetPath;

  const ArabicLetterVideo({
    required this.letter,
    required this.name,
    required this.key,
    required this.assetPath,
  });

  /// What the player and the tile announce: "ألف".
  String get title => name;
}

class ArabicLettersCatalog {
  static const String assetFolder = 'assets/video/arabic_letters';

  /// All 28 letters, in the order every Arabic alphabet chart uses.
  static const List<ArabicLetterVideo> clips = <ArabicLetterVideo>[
    ArabicLetterVideo(
        letter: 'أ',
        name: 'ألف',
        key: 'alif',
        assetPath: '$assetFolder/letter_alif_01.mp4'),
    ArabicLetterVideo(
        letter: 'ب',
        name: 'باء',
        key: 'baa',
        assetPath: '$assetFolder/letter_baa_01.mp4'),
    ArabicLetterVideo(
        letter: 'ت',
        name: 'تاء',
        key: 'taa',
        assetPath: '$assetFolder/letter_taa_01.mp4'),
    ArabicLetterVideo(
        letter: 'ث',
        name: 'ثاء',
        key: 'thaa',
        assetPath: '$assetFolder/letter_thaa_01.mp4'),
    ArabicLetterVideo(
        letter: 'ج',
        name: 'جيم',
        key: 'jeem',
        assetPath: '$assetFolder/letter_jeem_01.mp4'),
    ArabicLetterVideo(
        letter: 'ح',
        name: 'حاء',
        key: 'haa',
        assetPath: '$assetFolder/letter_haa_01.mp4'),
    ArabicLetterVideo(
        letter: 'خ',
        name: 'خاء',
        key: 'khaa',
        assetPath: '$assetFolder/letter_khaa_01.mp4'),
    ArabicLetterVideo(
        letter: 'د',
        name: 'دال',
        key: 'daal',
        assetPath: '$assetFolder/letter_daal_01.mp4'),
    ArabicLetterVideo(
        letter: 'ذ',
        name: 'ذال',
        key: 'zhaal',
        assetPath: '$assetFolder/letter_zhaal_01.mp4'),
    ArabicLetterVideo(
        letter: 'ر',
        name: 'راء',
        key: 'raa',
        assetPath: '$assetFolder/letter_raa_01.mp4'),
    ArabicLetterVideo(
        letter: 'ز',
        name: 'زاي',
        key: 'zaai',
        assetPath: '$assetFolder/letter_zaai_01.mp4'),
    ArabicLetterVideo(
        letter: 'س',
        name: 'سين',
        key: 'seen',
        assetPath: '$assetFolder/letter_seen_01.mp4'),
    ArabicLetterVideo(
        letter: 'ش',
        name: 'شين',
        key: 'sheen',
        assetPath: '$assetFolder/letter_sheen_01.mp4'),
    ArabicLetterVideo(
        letter: 'ص',
        name: 'صاد',
        key: 'saad',
        assetPath: '$assetFolder/letter_saad_01.mp4'),
    ArabicLetterVideo(
        letter: 'ض',
        name: 'ضاد',
        key: 'dhaad',
        assetPath: '$assetFolder/letter_dhaad_01.mp4'),
    ArabicLetterVideo(
        letter: 'ط',
        name: 'طاء',
        key: 'taa_heavy',
        assetPath: '$assetFolder/letter_taa_heavy_01.mp4'),
    ArabicLetterVideo(
        letter: 'ظ',
        name: 'ظاء',
        key: 'zhaa_heavy',
        assetPath: '$assetFolder/letter_zhaa_heavy_01.mp4'),
    ArabicLetterVideo(
        letter: 'ع',
        name: 'عين',
        key: 'ayn',
        assetPath: '$assetFolder/letter_ayn_01.mp4'),
    ArabicLetterVideo(
        letter: 'غ',
        name: 'غين',
        key: 'ghayn',
        assetPath: '$assetFolder/letter_ghayn_01.mp4'),
    ArabicLetterVideo(
        letter: 'ف',
        name: 'فاء',
        key: 'faa',
        assetPath: '$assetFolder/letter_faa_01.mp4'),
    ArabicLetterVideo(
        letter: 'ق',
        name: 'قاف',
        key: 'qaaf',
        assetPath: '$assetFolder/letter_qaaf_01.mp4'),
    ArabicLetterVideo(
        letter: 'ك',
        name: 'كاف',
        key: 'kaaf',
        assetPath: '$assetFolder/letter_kaaf_01.mp4'),
    ArabicLetterVideo(
        letter: 'ل',
        name: 'لام',
        key: 'laam',
        assetPath: '$assetFolder/letter_laam_01.mp4'),
    ArabicLetterVideo(
        letter: 'م',
        name: 'ميم',
        key: 'meem',
        assetPath: '$assetFolder/letter_meem_01.mp4'),
    ArabicLetterVideo(
        letter: 'ن',
        name: 'نون',
        key: 'noon',
        assetPath: '$assetFolder/letter_noon_01.mp4'),
    ArabicLetterVideo(
        letter: 'ه',
        name: 'هاء',
        key: 'haa_light',
        assetPath: '$assetFolder/letter_haa_light_01.mp4'),
    ArabicLetterVideo(
        letter: 'و',
        name: 'واو',
        key: 'waaw',
        assetPath: '$assetFolder/letter_waaw_01.mp4'),
    ArabicLetterVideo(
        letter: 'ي',
        name: 'ياء',
        key: 'yaa',
        assetPath: '$assetFolder/letter_yaa_01.mp4'),
  ];

  /// The alphabet in order, used by the tests to prove nothing is missing or
  /// duplicated.
  static const List<String> alphabet = <String>[
    'أ', 'ب', 'ت', 'ث', 'ج', 'ح', 'خ', 'د', 'ذ', 'ر', 'ز', 'س', 'ش', 'ص',
    'ض', 'ط', 'ظ', 'ع', 'غ', 'ف', 'ق', 'ك', 'ل', 'م', 'ن', 'ه', 'و', 'ي',
  ];

  static ArabicLetterVideo? byKey(String key) {
    for (final ArabicLetterVideo clip in clips) {
      if (clip.key == key) return clip;
    }
    return null;
  }
}
