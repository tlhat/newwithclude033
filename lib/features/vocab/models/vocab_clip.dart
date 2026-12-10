/// Shared clip shape for the two vocabulary sections: المدود and الكلمات.
///
/// Both sections show the text on screen because the clips do not write the
/// word (and on most المدود clips the long vowel is not said aloud), so the
/// tile and the player carry the Arabic themselves.
class VocabClip {
  /// Stable key, used for widget keys and tests.
  final String key;

  /// The long-vowel pair shown large, e.g. `با`. Empty for single words.
  final String pair;

  /// The word the clip teaches, e.g. `باب`.
  final String word;

  /// Bundled asset path.
  final String assetPath;

  const VocabClip({
    required this.key,
    required this.pair,
    required this.word,
    required this.assetPath,
  });
}

/// المدود: a letter with a long vowel, then a word built on it.
class MaddCatalog {
  static const String assetFolder = 'assets/video/madd';
  static const VocabClip _madd_01_baa_baab = VocabClip(
      key: 'madd_01_baa_baab',
      pair: 'با',
      word: 'باب',
      assetPath: '$assetFolder/madd_01_baa_baab_01.mp4');
  static const VocabClip _madd_02_boo_boom = VocabClip(
      key: 'madd_02_boo_boom',
      pair: 'بو',
      word: 'بوم',
      assetPath: '$assetFolder/madd_02_boo_boom_01.mp4');
  static const VocabClip _madd_03_bee_bait = VocabClip(
      key: 'madd_03_bee_bait',
      pair: 'بي',
      word: 'بيت',
      assetPath: '$assetFolder/madd_03_bee_bait_01.mp4');
  static const VocabClip _madd_04_taa_taaj = VocabClip(
      key: 'madd_04_taa_taaj',
      pair: 'تا',
      word: 'تاج',
      assetPath: '$assetFolder/madd_04_taa_taaj_01.mp4');
  static const VocabClip _madd_05_too_toot = VocabClip(
      key: 'madd_05_too_toot',
      pair: 'تو',
      word: 'توت',
      assetPath: '$assetFolder/madd_05_too_toot_01.mp4');
  static const VocabClip _madd_06_tee_teen = VocabClip(
      key: 'madd_06_tee_teen',
      pair: 'تي',
      word: 'تين',
      assetPath: '$assetFolder/madd_06_tee_teen_01.mp4');
  static const VocabClip _madd_07_jaa_jaami = VocabClip(
      key: 'madd_07_jaa_jaami',
      pair: 'جا',
      word: 'جامع',
      assetPath: '$assetFolder/madd_07_jaa_jaami_01.mp4');
  static const VocabClip _madd_08_joo_jowrab = VocabClip(
      key: 'madd_08_joo_jowrab',
      pair: 'جو',
      word: 'جورب',
      assetPath: '$assetFolder/madd_08_joo_jowrab_01.mp4');
  static const VocabClip _madd_09_jee_jeeraan = VocabClip(
      key: 'madd_09_jee_jeeraan',
      pair: 'جي',
      word: 'جيران',
      assetPath: '$assetFolder/madd_09_jee_jeeraan_01.mp4');
  static const VocabClip _madd_10_haa_haafilah = VocabClip(
      key: 'madd_10_haa_haafilah',
      pair: 'حا',
      word: 'حافلة',
      assetPath: '$assetFolder/madd_10_haa_haafilah_01.mp4');
  static const VocabClip _madd_11_hoo_hoot = VocabClip(
      key: 'madd_11_hoo_hoot',
      pair: 'حو',
      word: 'حوت',
      assetPath: '$assetFolder/madd_11_hoo_hoot_01.mp4');
  static const VocabClip _madd_12_hee_heetaan = VocabClip(
      key: 'madd_12_hee_heetaan',
      pair: 'حي',
      word: 'حيتان',
      assetPath: '$assetFolder/madd_12_hee_heetaan_01.mp4');
  static const VocabClip _madd_13_daa_daar = VocabClip(
      key: 'madd_13_daa_daar',
      pair: 'دا',
      word: 'دار',
      assetPath: '$assetFolder/madd_13_daa_daar_01.mp4');
  static const VocabClip _madd_14_doo_dood = VocabClip(
      key: 'madd_14_doo_dood',
      pair: 'دو',
      word: 'دود',
      assetPath: '$assetFolder/madd_14_doo_dood_01.mp4');
  static const VocabClip _madd_15_dee_deek = VocabClip(
      key: 'madd_15_dee_deek',
      pair: 'دي',
      word: 'ديك',
      assetPath: '$assetFolder/madd_15_dee_deek_01.mp4');
  static const VocabClip _madd_16_raa_raadyo = VocabClip(
      key: 'madd_16_raa_raadyo',
      pair: 'را',
      word: 'راديو',
      assetPath: '$assetFolder/madd_16_raa_raadyo_01.mp4');
  static const VocabClip _madd_17_roo_rooh = VocabClip(
      key: 'madd_17_roo_rooh',
      pair: 'رو',
      word: 'روح',
      assetPath: '$assetFolder/madd_17_roo_rooh_01.mp4');
  static const VocabClip _madd_18_ree_reeshah = VocabClip(
      key: 'madd_18_ree_reeshah',
      pair: 'ري',
      word: 'ريشة',
      assetPath: '$assetFolder/madd_18_ree_reeshah_01.mp4');
  static const VocabClip _madd_19_saa_saaah = VocabClip(
      key: 'madd_19_saa_saaah',
      pair: 'سا',
      word: 'ساعة',
      assetPath: '$assetFolder/madd_19_saa_saaah_01.mp4');
  static const VocabClip _madd_20_soo_sooq = VocabClip(
      key: 'madd_20_soo_sooq',
      pair: 'سو',
      word: 'سوق',
      assetPath: '$assetFolder/madd_20_soo_sooq_01.mp4');
  static const VocabClip _item_21_si_sirk = VocabClip(
      key: 'item_21_si_sirk',
      pair: 'سي',
      word: 'سيرك',
      assetPath: '$assetFolder/item_21_si_sirk_01.mp4');
  static const VocabClip _item_22_fa_fanoos = VocabClip(
      key: 'item_22_fa_fanoos',
      pair: 'فا',
      word: 'فانوس',
      assetPath: '$assetFolder/item_22_fa_fanoos_01.mp4');
  static const VocabClip _item_23_foo_fool = VocabClip(
      key: 'item_23_foo_fool',
      pair: 'فو',
      word: 'فول',
      assetPath: '$assetFolder/item_23_foo_fool_01.mp4');
  static const VocabClip _item_24_fee_feel = VocabClip(
      key: 'item_24_fee_feel',
      pair: 'في',
      word: 'فيل',
      assetPath: '$assetFolder/item_24_fee_feel_01.mp4');
  static const VocabClip _item_25_ka_kaas = VocabClip(
      key: 'item_25_ka_kaas',
      pair: 'كا',
      word: 'كاس',
      assetPath: '$assetFolder/item_25_ka_kaas_01.mp4');
  static const VocabClip _item_26_koo_koob = VocabClip(
      key: 'item_26_koo_koob',
      pair: 'كو',
      word: 'كوب',
      assetPath: '$assetFolder/item_26_koo_koob_01.mp4');
  static const VocabClip _item_27_kee_kees = VocabClip(
      key: 'item_27_kee_kees',
      pair: 'كي',
      word: 'كيس',
      assetPath: '$assetFolder/item_27_kee_kees_01.mp4');
  static const VocabClip _item_28_la_laaeb = VocabClip(
      key: 'item_28_la_laaeb',
      pair: 'لا',
      word: 'لاعب',
      assetPath: '$assetFolder/item_28_la_laaeb_01.mp4');
  static const VocabClip _item_29_lo_lowz = VocabClip(
      key: 'item_29_lo_lowz',
      pair: 'لو',
      word: 'لوز',
      assetPath: '$assetFolder/item_29_lo_lowz_01.mp4');
  static const VocabClip _item_30_lee_laymoon = VocabClip(
      key: 'item_30_lee_laymoon',
      pair: 'لي',
      word: 'ليمون',
      assetPath: '$assetFolder/item_30_lee_laymoon_01.mp4');

  /// The 30 clips in the order they were delivered.
  static const List<VocabClip> clips = <VocabClip>[
    _madd_01_baa_baab,
    _madd_02_boo_boom,
    _madd_03_bee_bait,
    _madd_04_taa_taaj,
    _madd_05_too_toot,
    _madd_06_tee_teen,
    _madd_07_jaa_jaami,
    _madd_08_joo_jowrab,
    _madd_09_jee_jeeraan,
    _madd_10_haa_haafilah,
    _madd_11_hoo_hoot,
    _madd_12_hee_heetaan,
    _madd_13_daa_daar,
    _madd_14_doo_dood,
    _madd_15_dee_deek,
    _madd_16_raa_raadyo,
    _madd_17_roo_rooh,
    _madd_18_ree_reeshah,
    _madd_19_saa_saaah,
    _madd_20_soo_sooq,
    _item_21_si_sirk,
    _item_22_fa_fanoos,
    _item_23_foo_fool,
    _item_24_fee_feel,
    _item_25_ka_kaas,
    _item_26_koo_koob,
    _item_27_kee_kees,
    _item_28_la_laaeb,
    _item_29_lo_lowz,
    _item_30_lee_laymoon,
  ];

  static VocabClip? byKey(String key) {
    for (final VocabClip clip in clips) {
      if (clip.key == key) return clip;
    }
    return null;
  }
}

/// الكلمات: ten standalone words.
class ArabicWordsCatalog {
  static const String assetFolder = 'assets/video/words';
  static const VocabClip _item_31_qotta = VocabClip(
      key: 'item_31_qotta',
      pair: '',
      word: 'قطة',
      assetPath: '$assetFolder/item_31_qotta_01.mp4');
  static const VocabClip _item_32_kalb = VocabClip(
      key: 'item_32_kalb',
      pair: '',
      word: 'كلب',
      assetPath: '$assetFolder/item_32_kalb_01.mp4');
  static const VocabClip _item_33_arnab = VocabClip(
      key: 'item_33_arnab',
      pair: '',
      word: 'أرنب',
      assetPath: '$assetFolder/item_33_arnab_01.mp4');
  static const VocabClip _item_34_asfoor = VocabClip(
      key: 'item_34_asfoor',
      pair: '',
      word: 'عصفور',
      assetPath: '$assetFolder/item_34_asfoor_01.mp4');
  static const VocabClip _item_35_feel = VocabClip(
      key: 'item_35_feel',
      pair: '',
      word: 'فيل',
      assetPath: '$assetFolder/item_35_feel_01.mp4');
  static const VocabClip _item_36_asad = VocabClip(
      key: 'item_36_asad',
      pair: '',
      word: 'أسد',
      assetPath: '$assetFolder/item_36_asad_01.mp4');
  static const VocabClip _item_37_batta = VocabClip(
      key: 'item_37_batta',
      pair: '',
      word: 'بطة',
      assetPath: '$assetFolder/item_37_batta_01.mp4');
  static const VocabClip _item_38_kharoof = VocabClip(
      key: 'item_38_kharoof',
      pair: '',
      word: 'خروف',
      assetPath: '$assetFolder/item_38_kharoof_01.mp4');
  static const VocabClip _item_39_toffaha = VocabClip(
      key: 'item_39_toffaha',
      pair: '',
      word: 'تفاحة',
      assetPath: '$assetFolder/item_39_toffaha_01.mp4');
  static const VocabClip _item_40_moza = VocabClip(
      key: 'item_40_moza',
      pair: '',
      word: 'موزة',
      assetPath: '$assetFolder/item_40_moza_01.mp4');

  /// The ten clips in the order they were delivered.
  static const List<VocabClip> clips = <VocabClip>[
    _item_31_qotta,
    _item_32_kalb,
    _item_33_arnab,
    _item_34_asfoor,
    _item_35_feel,
    _item_36_asad,
    _item_37_batta,
    _item_38_kharoof,
    _item_39_toffaha,
    _item_40_moza,
  ];

  static VocabClip? byKey(String key) {
    for (final VocabClip clip in clips) {
      if (clip.key == key) return clip;
    }
    return null;
  }
}
