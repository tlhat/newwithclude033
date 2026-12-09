# Arabic letters video section ("حروف عربي")

The app's own alphabet: 28 short clips, one per letter, in a section of its own
inside the Academy tab. The English letters keep their separate section; the
two are never mixed.

## What is in the build

- 28 clips in `assets/video/arabic_letters/`, named `letter_<key>_01.mp4`,
  720x1280 portrait, H.264 + AAC, 8.0 s each, 1.5-2.3 MB per clip, 51 MB in
  total. Every clip has audio: Egyptian Arabic, "حرف الألف، أ أسد، يلا قول
  معايا، أسد."
- Keys follow the letter names: `alif, baa, taa, thaa, jeem, haa, khaa, daal,
  zhaal, raa, zaai, seen, sheen, saad, dhaad, taa_heavy, zhaa_heavy, ayn,
  ghayn, faa, qaaf, kaaf, laam, meem, noon, haa_light, waaw, yaa`.
  `haa` is ح and `haa_light` is ه; `taa_heavy` is ط, `zhaa_heavy` is ظ.
- The video draws the letter only in its first seconds, then the letter fades
  out. The player therefore keeps the letter and its name pinned at the top
  for the whole clip: the letter never depends on the picture.
- `letter_zaai_01.mp4` has baked-in Arabic text ("حرف الزاي!") that the other
  clips do not have. Not a blocker; worth re-rendering without text next time.
- Free like the English section: no `Entitlements` lock.

## Where it lives

- `lib/features/letters/models/arabic_letter_media.dart` - the 28-letter
  catalog and the canonical order the tests check against.
- `lib/features/letters/screens/arabic_letters_section_screen.dart` - the grid
  (4 columns, letter + name on each tile).
- `lib/features/letters/screens/arabic_letter_video_screen.dart` - the player:
  letter badge held on screen, position counter, autoplay, tap to pause,
  replay, previous/next letter, and an Arabic fallback when a phone cannot
  decode the clip.
- Entry: `_ArabicLettersVideoBanner` in `haneen_academy_screen.dart`, the first
  card under the trial banner in the Academy tab.
- `test/arabic_letters_section_test.dart` fails the build when a clip is
  missing, empty, undeclared in pubspec, or when a letter is unmapped or out
  of order.

## Replacing or adding a clip

Keep the same name and drop the file in the same folder; nothing else changes.
If a new clip is added for a letter, update `assetPath` (and `hasSound` for the
English catalog) only if the file name changes.

## Size

The two letter sections now add about 108 MB of video to the bundle (57 MB
English + 51 MB Arabic). That pushes the Play bundle past the 200 MB limit for
a base download, so a Play upload needs Play Asset Delivery (on-demand packs)
before it will be accepted. Test APKs from GitHub Actions are unaffected.
