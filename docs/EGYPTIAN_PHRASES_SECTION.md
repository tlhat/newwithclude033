# Egyptian phrases video section ("جمل مصرية")

15 everyday sentences a child actually says at home, in their own section next
to the two letters sections. Free, offline, bundled.

## What is in the build

- 15 clips in `assets/video/phrases/`, named `phrase_<NN>_<key>_01.mp4`,
  720x1280, H.264 + AAC, 8.0 s each, 1.5-2.0 MB per clip, 25 MB in total.
- Each clip says the sentence twice with "يلا قول معايا" between them, then
  praise ("شاطر جدًا يا بطل" / "برافو عليك"). The phrase is never written on the
  video, so the tile and the player carry the Arabic text.
- Known small flaws in the audio, not blockers: `phrase_06` (أنا زعلان) and
  `phrase_13` (صباح الخير) end with an extra odd word that may be a sound
  effect, and `phrase_11` (نظّف المكان) and `phrase_15` (شكرًا جدًا) do not
  repeat the sentence after "يلا قول معايا".

## Where it lives

- `lib/features/phrases/models/egyptian_phrase_media.dart` - key, Arabic text
  and asset path for each phrase.
- `lib/features/phrases/screens/egyptian_phrases_section_screen.dart` - the
  2-column grid, sentence on each tile.
- `lib/features/phrases/screens/egyptian_phrase_video_screen.dart` - the
  player: sentence pinned on screen, position counter ("٣ من ١٥"), autoplay,
  tap to pause, replay, previous/next, Arabic fallback if the phone cannot
  decode the clip.
- Entry: `_EgyptianPhrasesVideoBanner` in `haneen_academy_screen.dart`,
  directly under the Arabic letters card.
- `test/egyptian_phrases_section_test.dart` fails the build when a clip is
  missing, empty, undeclared in pubspec, or when a phrase is unmapped.

## Adding a phrase

Drop the file in `assets/video/phrases/` as
`phrase_<NN>_<key>_01.mp4` and add one entry to `EgyptianPhrasesCatalog.clips`
with the Arabic text. The tests check that the file exists.
