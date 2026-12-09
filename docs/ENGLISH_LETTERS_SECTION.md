# English letters video section ("حروف إنجليزي")

A section of its own inside the Academy tab: a grid of the English letters,
each tile playing one short clip. It is kept separate from the Arabic letters
track on purpose, so a child never mixes the two alphabets.

## What is in the build

- 19 clips, `a` to `s`, in `assets/video/english_letters/`:
  `letter_<letter>_01.mp4`, 720x1280 portrait, H.264 + AAC, about 10 s each,
  1.9-4.0 MB per clip, 57 MB in total.
- `letter_g_01.mp4` was delivered with **no audio track at all** and lasts
  7.9 s instead of 10 s. It is shown anyway, with a "بدون صوت" mark on its
  tile and in the player, until a voiced copy replaces it.
- `t` to `z` do not exist yet. They are listed at the end of the section as
  "الباقي قريبًا" instead of being hidden, so the gap stays visible.
- The section is **free** (no `Entitlements` lock): it is meant to be judged
  before paying.

## Where it lives in the app

- `lib/features/letters/models/english_letter_media.dart` - the catalog
  (letter -> asset path, which clips have sound, the missing letters).
- `lib/features/letters/screens/english_letters_section_screen.dart` - the
  grid screen.
- `lib/features/letters/screens/english_letter_video_screen.dart` - the
  player: autoplay, tap to pause, replay, previous/next letter, and an Arabic
  fallback when the phone cannot decode the clip.
- Entry: a banner card in the Academy tab
  (`_EnglishLettersVideoBanner` in `haneen_academy_screen.dart`).
- `test/english_letters_section_test.dart` fails the build if a clip is
  missing, empty, or not declared in `pubspec.yaml`.

## Adding the rest of the alphabet (t to z)

1. Export the clip with the same settings: 720p, H.264, AAC 96k, 25-30 fps,
   10 s, and name it `letter_t_01.mp4`, `letter_u_01.mp4`, ...
2. Drop the files in `assets/video/english_letters/`.
3. Add one line per letter to `EnglishLettersCatalog.clips` and remove that
   letter from `EnglishLettersCatalog.upcomingLetters`.
4. The tests will pass only when the file is really there.

No new dependency and no new asset folder entry in `pubspec.yaml` is needed:
the folder is already declared.

## Size, and the Play limit

Bundling the clips adds 57 MB to the app. The APK for testers is fine, but the
Play bundle is close to Google Play's 200 MB download limit once the whole
alphabet is in. When the section grows, move the clips to Play Asset Delivery
(on-demand packs) instead of the base bundle: the app stays small and the
clips download only when a child opens the section. That is a build change,
not a code change in the screens.
