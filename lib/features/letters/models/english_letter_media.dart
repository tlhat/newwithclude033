/// The English-letters video section.
///
/// Every letter has one short clip that ships inside the app (bundled asset),
/// so the section works offline like the rest of the app: no server, no
/// Firebase, nothing to download. Each clip shows the capital and the small
/// letter with an English word, so the section keeps its own Arabic labels and
/// stays visually separate from the Arabic letters track.
class EnglishLetterVideo {
  /// Lowercase letter, also the stable id of the clip.
  final String letter;

  /// Bundled asset path, e.g. `assets/video/english_letters/letter_a_01.mp4`.
  final String assetPath;

  /// False when the clip has no audio track at all.
  final bool hasSound;

  const EnglishLetterVideo({
    required this.letter,
    required this.assetPath,
    this.hasSound = true,
  });

  String get upper => letter.toUpperCase();

  /// What the tile and the player show: "A a".
  String get title => '$upper $letter';
}

class EnglishLettersCatalog {
  /// Folder the clips live in. Keep the file names `letter_<x>_01.mp4`.
  static const String assetFolder = 'assets/video/english_letters';

  /// The clips that exist today, a to s, in order.
  static const List<EnglishLetterVideo> clips = <EnglishLetterVideo>[
    EnglishLetterVideo(
        letter: 'a', assetPath: '$assetFolder/letter_a_01.mp4'),
    EnglishLetterVideo(
        letter: 'b', assetPath: '$assetFolder/letter_b_01.mp4'),
    EnglishLetterVideo(
        letter: 'c', assetPath: '$assetFolder/letter_c_01.mp4'),
    EnglishLetterVideo(
        letter: 'd', assetPath: '$assetFolder/letter_d_01.mp4'),
    EnglishLetterVideo(
        letter: 'e', assetPath: '$assetFolder/letter_e_01.mp4'),
    EnglishLetterVideo(
        letter: 'f', assetPath: '$assetFolder/letter_f_01.mp4'),
    // This clip was delivered without an audio track; it is shown anyway and
    // the tile carries a "no sound" mark until a voiced copy replaces it.
    EnglishLetterVideo(
        letter: 'g',
        assetPath: '$assetFolder/letter_g_01.mp4',
        hasSound: false),
    EnglishLetterVideo(
        letter: 'h', assetPath: '$assetFolder/letter_h_01.mp4'),
    EnglishLetterVideo(
        letter: 'i', assetPath: '$assetFolder/letter_i_01.mp4'),
    EnglishLetterVideo(
        letter: 'j', assetPath: '$assetFolder/letter_j_01.mp4'),
    EnglishLetterVideo(
        letter: 'k', assetPath: '$assetFolder/letter_k_01.mp4'),
    EnglishLetterVideo(
        letter: 'l', assetPath: '$assetFolder/letter_l_01.mp4'),
    EnglishLetterVideo(
        letter: 'm', assetPath: '$assetFolder/letter_m_01.mp4'),
    EnglishLetterVideo(
        letter: 'n', assetPath: '$assetFolder/letter_n_01.mp4'),
    EnglishLetterVideo(
        letter: 'o', assetPath: '$assetFolder/letter_o_01.mp4'),
    EnglishLetterVideo(
        letter: 'p', assetPath: '$assetFolder/letter_p_01.mp4'),
    EnglishLetterVideo(
        letter: 'q', assetPath: '$assetFolder/letter_q_01.mp4'),
    EnglishLetterVideo(
        letter: 'r', assetPath: '$assetFolder/letter_r_01.mp4'),
    EnglishLetterVideo(
        letter: 's', assetPath: '$assetFolder/letter_s_01.mp4'),
  ];

  /// Letters that still need a clip from the parent. They are listed in the
  /// section as "قريبًا" instead of being hidden, so the gap is visible.
  static const List<String> upcomingLetters = <String>[
    't',
    'u',
    'v',
    'w',
    'x',
    'y',
    'z',
  ];

  static EnglishLetterVideo? byLetter(String letter) {
    for (final EnglishLetterVideo clip in clips) {
      if (clip.letter == letter) return clip;
    }
    return null;
  }
}
