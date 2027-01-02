# Changelog

All notable changes to the classics pack are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions are calendar versions
`YYYY.MM.N`.

## [Unreleased]

### Changed

- README: which comparison was made with which pack; the text poses are left out of the
  comparison with Wine; pack 2027.01.5 installed with the `.deb`, the `.rpm` and the
  Flatpak of bentwire 0.20.0.
- Checked with bentwire 0.20.2, which reads characters, themes and pack archives more
  strictly: `check.sh` passes, its converter gives every `.bwc`, `CONTENTS.md` and the
  balloon theme byte for byte, and its tarball, `.deb`, `.rpm` and Flatpak install pack
  2027.01.5. CI uses bentwire 0.20.2.
- Checked with bentwire 0.20.4, which installs the pack release it names (2027.01.5)
  and checks it against a SHA-256 in the binary: `check.sh` passes, its converter gives
  the pack byte for byte, and its tarball installs 2027.01.5. README says which release
  `bentwire characters install classics` fetches from 0.20.4 on, and that `tar` is not
  used since 0.20.2. CI uses bentwire 0.20.4.

## [2027.01.5] - 2027-01-01

Requires bentwire 0.1.0 or later; checked with bentwire 0.20.0. 61 characters. One
character changed, `scribble-97`; the other 60 `.bwc`, the balloon theme and the
pictures in `gallery/` and `screenshots/` are unchanged.

### Changed

- `scribble-97` converted again with bentwire 0.20.0: its converter draws text in Courier
  New with Liberation Mono (SIL OFL 1.1) instead of Tahoma, which changes four pictures
  of Scribble, at both sizes. The pack holds pictures of the text and no font file; the
  README names the fonts and their licences.
- CI checks the pack with the released bentwire 0.20.0.
- `check.sh`, step 5: the balloon of a question must be drawn with the theme of the pack,
  which bentwire 0.20.0 names in its test interface; the check needs that version.
- README: conversion, gallery, pictures, the run of all animations and the install with
  the `.deb`, the `.rpm` and the Flatpak repeated with bentwire 0.20.0; no picture
  replaced.
- README: the comparison with a second reader of the format now covers all 25 Agent
  characters, their mouths, and the states, transitions and strings of the `.ACT` actors;
  the 101 states without a number of the Office 97 actors are aliases added by bentwire's
  converter.

## [2027.01.4] - 2027-01-01

Requires bentwire 0.1.0 or later; checked with bentwire 0.18.1. 61 characters, every
`.bwc`, the balloon theme and every picture unchanged; this release changes the
documentation and the checks.

### Added

- `loops.sh` adds a never-ending animation to an existing `loops.txt` only with
  `--accept-new-endless`, so a broken conversion is not listed by accident.
- `check.sh` fails if the counts of never-ending and long-running animations in the
  README are not those of `loops.txt`.
- `check.sh`, step 5: every character must show its sentence in a word balloon (or
  none, if its file turns the balloon off), open its menu on a right click and return
  the clicked button of a question.
- README: the frame sounds of the `.ACT` actors and the durations, branches, exits and
  sounds of 21 Agent characters compared with a second reader of the format.

## [2027.01.3] - 2027-01-01

Requires bentwire 0.1.0 or later; checked with bentwire 0.18.1. 61 characters, every
`.bwc`, the balloon theme and every picture unchanged; this release changes the
documentation and the checks.

### Added

- `loops.sh` (in the repository, not in the release archive) writes `loops.txt` from the
  frames of the `.bwc` files, and `check.sh` fails if the two do not agree.
- README: the four animations that end within seconds or never are like that in the
  original files.
- README: bentwire never shows the three leftover pictures of Rocky of Office 97.
- README: frame durations and branches of the 36 `.ACT` actors compared with a second
  reader of the format.

## [2027.01.2] - 2027-01-01

Requires bentwire 0.1.0 or later; checked with bentwire 0.18.1. 61 characters, every
`.bwc`, the balloon theme and every picture unchanged; this release changes the
documentation and the checks.

### Added

- `loops.txt` (in the repository, not in the release archive) and its use in step 5 of
  `check.sh`: the 381 animations that never end must not end before they are stopped,
  28 that can run very long by chance are stopped without a verdict, and every other
  animation has to end within 1800 seconds of the fake clock. Until now an animation that had become endless passed.
- README: which animations can run very long, and that the three leftover pictures of
  Rocky of Office 97 sit in frames of duration 0, which bentwire does not draw.
- README: how many poses of the bitmap actors the untested placement rule affects.
- README: a second support for the colours of `rocky-earlygreetings-act`, from its
  pictures scaled down against those of `rocky-greetings-act`.

### Changed

- README: the `.rpm` and the Flatpak of bentwire 0.18.1 install the pack as well.

## [2027.01.1] - 2027-01-01

Requires bentwire 0.1.0 or later; checked with bentwire 0.18.0 and 0.18.1. 61 characters,
every `.bwc`, the balloon theme and every picture unchanged; this release changes the
documentation and the checks.

### Added

- `check.sh` step 5: every character shows, plays each animation of its manifest (and
  each group of an Office 97 actor) and says a sentence in the headless daemon on its
  fake clock. A request that fails, a warning in the log, or a listing that differs from
  the manifest fails the check. CI runs it; it needs `busctl`.
- README: the full run of all animations and the gallery pictures repeated with bentwire
  0.18.0; no picture changed.
- README, Fidelity: how much the untested placement rule of the vector actors matters.
- README, Fidelity: how far the colours borrowed for the two Greetings Workshop actors
  are supported, and three leftover pictures in Rocky of Office 97.

### Changed

- CI checks the pack with the released bentwire 0.18.1.
- README: bentwire 0.18.1 names the missing `curl` on install, and its `.deb` and `.rpm`
  recommend it.

## [2027.01.0] - 2027-01-01

Requires bentwire 0.1.0 or later; checked with bentwire 0.18.0. 61 characters, every
`.bwc`, the balloon theme and every picture unchanged; this release changes the
documentation only.

### Added

- README, Fidelity: the pictures of the 26 vector actors compared with the original
  drawings played by Wine's GDI, all 20688 poses at 1x and 2x; frame durations compared
  for all 25 Agent characters.
- README section "Troubleshooting".
- README: the pictures compared again with bentwire 0.18.0, none replaced; the PNGs are
  byte-identical once the desktop has settled, no longer "on every run".
- README: `bentwire characters install classics` needs `curl` and `tar`; checked with the
  `.deb`, the `.rpm` and the Flatpak of bentwire 0.18.0.
- README: GitHub pauses the weekly CI run after 60 days without activity.

## [2026.12.2] - 2026-12-31

Requires bentwire 0.1.0 or later; checked with bentwire 0.17.0 and 0.18.0. 61 characters,
every `.bwc` and the balloon theme unchanged: the bentwire 0.17.0 converter regenerates all
of them byte-identically.

### Added

- `CHARACTERS.md`: size, animations, frames, sounds, mouth pictures and languages of every
  character, made by `characters.sh` from the `.bwc` files; `check.sh` fails when it is
  not current.
- README section "Fidelity": what was compared between the originals and the pack
  (animations, frames, sounds, regeneration and a full run in bentwire 0.17.0), and which
  oddities come from the originals.

### Changed

- Six GIFs in `screenshots/` recorded again with the released bentwire 0.14.0 (`hero`,
  `appear`, `ask`, `menu`, `drag`, `tour`). They show the same scenes; two recordings
  agree byte for byte except for one short frame in the tour. Against the earlier
  pictures some frame times differ by 50 to 100 ms, `menu.gif` has no separate frame
  between the pointer reaching an item and its highlight, the pauses between the
  characters of the tour are shorter, and the tour's GIF palette keeps the skin tones of
  Merlin's face. The seven PNGs and `say.gif` come out byte-identical and are unchanged.
  The pictures are not part of the release archive.
- CI checks the pack with the released bentwire 0.18.0, and every week with the newest
  bentwire release.

## [2026.12.1] - 2026-12-23

Requires bentwire 0.1.0 or later; checked with bentwire 0.13.0. 61 characters, every
`.bwc` unchanged: the bentwire 0.13.0 converter regenerates all of them byte-identically.

### Removed

- Office balloon theme: `bullet-tip.png`, `arrow-up.png` and `arrow-down.png`. No
  `theme.toml` key names them, bentwire never loaded them, and the bentwire 0.13.0
  converter no longer writes them. The balloon looks the same.

### Changed

- CI checks the pack with the released bentwire 0.13.0.

## [2026.12.0] - 2026-12-10

Requires bentwire 0.1.0 or later; checked with bentwire 0.11.0. 61 characters, every
`.bwc`, the balloon theme and every picture unchanged: the bentwire 0.11.0 converter
regenerates all of them byte-identically.

### Added

- `check.sh` checks the pack without the originals: the structure of `pack.toml`,
  `CONTENTS.md`, `sources.sh` and every `.bwc`, all 1160 sounds with `flac -t`, the links
  in the documentation, and that a headless `bentwired` lists and selects every character
  without a warning. CI runs it with the released bentwire 0.11.0 and compares the latest
  release with its tag.

### Changed

- README: install with `bentwire characters install classics`.
- The release archive leaves out `check.sh` and `.github/`.

## [2026.11.4] - 2026-11-28

Requires bentwire 0.1.0 or later. 61 characters, pictures unchanged.

### Fixed

- Sounds: the FLAC files declared a minimum block size smaller than their fixed block size,
  so `flac -d` and `flac -t` warned that frame numbers did not increase (748 of 1160
  sounds). All 1160 are rewritten with the bentwire 0.7 converter: only the two bytes of
  that field change, every sound decodes to the same PCM as before, and no file warns.

## [2026.11.3] - 2026-11-27

Requires bentwire 0.1.0 or later. 61 characters, every picture pixel-identical to
2026.11.2 (checked frame by frame at every size, with and without smooth edges).

### Changed

- Smaller: every sheet regenerated with the bentwire 0.6 PNG writer (the smallest indexed
  bit depth, libdeflate at level 12). The installed pack shrinks from 91.1 MB to 71.4 MB,
  the release archive from 86.7 MB to 67.7 MB. The archive no longer carries the README
  pictures (`gallery/`, `screenshots/`).
- Office balloon theme: the frames of the buttons and bullets are extracted in the state
  order proven from the original (normal, hot, pressing, pressed, disabled; bentwire
  R-OB-8, R-OB-11), and the scroll arrows have their 5 frames of 17x9 (R-OB-36). With
  bentwire 0.6 a focused button keeps its state picture and shows a focus rectangle around
  its caption, as in Office.

## [2026.11.2] - 2026-11-12

Requires bentwire 0.1.0 or later. 61 characters; all but the two Greetings Workshop actors
are unchanged (regenerated byte-identically). bentwire 0.1.1 loads this pack as before; the
new labels show with bentwire 0.1.2.

### Fixed

- `rocky-greetings-act` and `rocky-earlygreetings-act` showed coloured noise: they were
  converted with the Office palette, but they index a Greetings Workshop palette that no
  source file carries. Their colours now come from `rocky-97`, which shows the same
  pictures in the Office palette (`palette-from` in `options.txt`, bentwire A-CONV-7). The
  colours are those of the Office variant, not the lost original palette.

### Changed

- Every character is shown with its product: "Clippit (Office 97)", "Merlin (Microsoft
  Agent 1.5)", "Al (Microsoft Agent 1.5, third-party)". No two characters share a label in
  `bentwire characters`, the gallery, the tray menu or the README gallery table.
- `pack.toml` holds the per-id labels where the files cannot tell (`[labels.<id>]`, name
  and product) and the product order of the README gallery table; it replaces
  `gallery.tsv`, and `regenerate.sh` no longer writes `pack.toml`.
- `dolphin-97` is listed as Kairu and `offlady-97` as Saeko-sensei (both files only have a
  Japanese entry, which left the name empty); `tutor-act`, whose file calls it "Unnamed",
  is listed as Tutor (My Personal Tutor).
- `tofflogo-97`, the still Office Logo, is told apart from `logo-97` as "Office 97,
  static"; `rocky-earlygreetings-act` from `rocky-greetings-act` as "Greetings Workshop,
  early version". Both Greetings Workshop files name their dog Rover, so the names stay;
  the ids keep the file stem ROCKY (A-ID-1), so saved selections keep working.

## [2026.11.1] - 2026-11-11

Requires bentwire 0.1.0 or later. 61 characters.

### Added

- Four characters: `genie`, `peedy` and `robby` (Microsoft Agent 2.0, from their complete
  `.acs` files) and `ozzar-15` (Agent 1.5, third-party, all 106 animations).
- `gallery/<id>.png`: every character in its rest pose at 1x on a transparent background,
  made by bentwire's `scripts/gallery.sh`, byte-identical on every run; the README shows
  them as a grid with name, id, family and source product.
- Screenshots and animated GIFs on a KDE Plasma desktop.
- A note to Microsoft at the top of the README.

### Changed

- `regenerate.sh` and `sources.sh` take the original files from `BENTWIRE_SOURCES`, one or
  more directories with your own copies in any layout, found by file name and verified by
  SHA-256. This replaces the two variables of 2026.11.0. `CONTENTS.md` names source files
  only.
- The Agent 2.0 web characters (ACF + ACA) and `ZVISIBLE.ACT` are no longer in the source
  list; `CONTENTS.md` says why.
- The README follows a new layout: header, note, gallery, characters, install, regenerate,
  screenshots.
- The 57 characters of 2026.11.0 are unchanged (regenerated byte-identically).

## [2026.11.0] - 2026-11-11

First release. Requires bentwire 0.1.0 or later.

### Added

- 57 characters converted into the bentwire format: 12 Agent 2.0, 9 Agent 1.5, 15 Office 97,
  18 Microsoft Bob and 3 other ACT actors.
- The Office XP balloon theme `balloon-themes/office`, from `OBALLOON.DLL` 10.0.2607.
- `regenerate.sh` and `sources.sh` to rebuild the pack byte-identically from the original
  files; `CONTENTS.md` with the source of every character and every excluded source.
- Screenshots of bentwire with these characters.

[Unreleased]: https://github.com/mschabhuettl/bentwire-classics/compare/2027.01.5...HEAD
[2027.01.5]: https://github.com/mschabhuettl/bentwire-classics/compare/2027.01.4...2027.01.5
[2027.01.4]: https://github.com/mschabhuettl/bentwire-classics/compare/2027.01.3...2027.01.4
[2027.01.3]: https://github.com/mschabhuettl/bentwire-classics/compare/2027.01.2...2027.01.3
[2027.01.2]: https://github.com/mschabhuettl/bentwire-classics/compare/2027.01.1...2027.01.2
[2027.01.1]: https://github.com/mschabhuettl/bentwire-classics/compare/2027.01.0...2027.01.1
[2027.01.0]: https://github.com/mschabhuettl/bentwire-classics/compare/2026.12.2...2027.01.0
[2026.12.2]: https://github.com/mschabhuettl/bentwire-classics/compare/2026.12.1...2026.12.2
[2026.12.1]: https://github.com/mschabhuettl/bentwire-classics/compare/2026.12.0...2026.12.1
[2026.12.0]: https://github.com/mschabhuettl/bentwire-classics/compare/2026.11.4...2026.12.0
[2026.11.4]: https://github.com/mschabhuettl/bentwire-classics/compare/2026.11.3...2026.11.4
[2026.11.3]: https://github.com/mschabhuettl/bentwire-classics/compare/2026.11.2...2026.11.3
[2026.11.2]: https://github.com/mschabhuettl/bentwire-classics/compare/2026.11.1...2026.11.2
[2026.11.1]: https://github.com/mschabhuettl/bentwire-classics/compare/2026.11.0...2026.11.1
[2026.11.0]: https://github.com/mschabhuettl/bentwire-classics/releases/tag/2026.11.0
