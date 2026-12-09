/// The Egyptian-phrases video section: 15 everyday sentences.
///
/// Every clip ships inside the app, so the section works offline. The phrase
/// is never written on the video, so the tile and the player show the Arabic
/// text themselves.
class EgyptianPhraseVideo {
  /// File-name key, e.g. `ayez_maya` for `phrase_01_ayez_maya_01.mp4`.
  final String key;

  /// The sentence as it is written for the parent: عايز ميّة.
  final String text;

  /// Bundled asset path.
  final String assetPath;

  const EgyptianPhraseVideo({
    required this.key,
    required this.text,
    required this.assetPath,
  });
}

class EgyptianPhrasesCatalog {
  static const String assetFolder = 'assets/video/phrases';

  /// The phrases in the order the clips were delivered.
  static const List<EgyptianPhraseVideo> clips = <EgyptianPhraseVideo>[
    EgyptianPhraseVideo(
        key: 'ayez_maya',
        text: 'عايز ميّة',
        assetPath: '$assetFolder/phrase_01_ayez_maya_01.mp4'),
    EgyptianPhraseVideo(
        key: 'ana_gaaan',
        text: 'أنا جعان',
        assetPath: '$assetFolder/phrase_02_ana_gaaan_01.mp4'),
    EgyptianPhraseVideo(
        key: 'yalla_nenam',
        text: 'يلا ننام',
        assetPath: '$assetFolder/phrase_03_yalla_nenam_01.mp4'),
    EgyptianPhraseVideo(
        key: 'bahebbak_ya_mama',
        text: 'بحبك يا ماما',
        assetPath: '$assetFolder/phrase_04_bahebbak_ya_mama_01.mp4'),
    EgyptianPhraseVideo(
        key: 'ana_khallast',
        text: 'أنا خلّصت',
        assetPath: '$assetFolder/phrase_05_ana_khallast_01.mp4'),
    EgyptianPhraseVideo(
        key: 'ana_zaalan',
        text: 'أنا زعلان',
        assetPath: '$assetFolder/phrase_06_ana_zaalan_01.mp4'),
    EgyptianPhraseVideo(
        key: 'yalla_nelaab',
        text: 'يلا نلعب',
        assetPath: '$assetFolder/phrase_07_yalla_nelaab_01.mp4'),
    EgyptianPhraseVideo(
        key: 'eftah_elbab',
        text: 'افتح الباب',
        assetPath: '$assetFolder/phrase_08_eftah_elbab_01.mp4'),
    EgyptianPhraseVideo(
        key: 'ana_shater',
        text: 'أنا شاطر',
        assetPath: '$assetFolder/phrase_09_ana_shater_01.mp4'),
    EgyptianPhraseVideo(
        key: 'hat_eidak',
        text: 'هات إيدك',
        assetPath: '$assetFolder/phrase_10_hat_eidak_01.mp4'),
    EgyptianPhraseVideo(
        key: 'naddaf_elmakan',
        text: 'نظّف المكان',
        assetPath: '$assetFolder/phrase_11_naddaf_elmakan_01.mp4'),
    EgyptianPhraseVideo(
        key: 'aghsel_eidi',
        text: 'أغسل إيدي',
        assetPath: '$assetFolder/phrase_12_aghsel_eidi_01.mp4'),
    EgyptianPhraseVideo(
        key: 'sabah_elkheir',
        text: 'صباح الخير',
        assetPath: '$assetFolder/phrase_13_sabah_elkheir_01.mp4'),
    EgyptianPhraseVideo(
        key: 'tasleeh_elalaab',
        text: 'تصليح الألعاب',
        assetPath: '$assetFolder/phrase_14_tasleeh_elalaab_01.mp4'),
    EgyptianPhraseVideo(
        key: 'shokran_giddan',
        text: 'شكرًا جدًا',
        assetPath: '$assetFolder/phrase_15_shokran_giddan_01.mp4'),
  ];

  static EgyptianPhraseVideo? byKey(String key) {
    for (final EgyptianPhraseVideo clip in clips) {
      if (clip.key == key) return clip;
    }
    return null;
  }
}
