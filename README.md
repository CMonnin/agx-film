# agx

*AgX: silver halide, the light-sensitive crystals in film and photographic paper.*

Scan film on a flatbed scanner and keep an orderly archive of it: one folder per roll, the raw
16-bit scan as the preservation master, a pixel hash that proves it unchanged, and JPEG proofs.

It drives any [SANE](http://www.sane-project.org/) scanner with a transparency unit through
`scanimage`. It was built on an Epson Perfection V750 (`epson2` backend), and its defaults suit
that scanner; for another, set the scanner's film options in the config (see
[Configuration](#configuration)).

The idea: the raw negative scan of the whole bed is the archive and the editing source (e.g.
darktable's negadoctor or RawTherapee's Film Negative); a levelled JPEG positive is the proof for
picking frames to print or edit.

## Install

Needs bash, Python 3 with NumPy, SANE (`scanimage`), libvips,
exiftool and jq. Optional: feh (placement preview) and notify-send (desktop popups).

```sh
# Arch
sudo pacman -S sane python-numpy libvips perl-image-exiftool jq feh libnotify
# Debian / Ubuntu
sudo apt install sane-utils python3-numpy libvips-tools libimage-exiftool-perl jq feh libnotify-bin

git clone https://github.com/CMonnin/agx-film.git
cd agx-film
ln -s "$PWD/agx" "$PWD/agx-positive" "$PWD/agx-split" "$PWD/agx-meta" "$PWD/agx-area" ~/.local/bin/
```

The scripts call each other by name, so they need to be on your `PATH`. `agx-meta` finds
`agx.exiftool` (the XMP namespace) next to its real path, so link it rather than copy it.

## Configuration

Optional: copy `config.example` to `~/.config/agx/config` and edit it. It sets:

- `AGX_DIR`: where rolls are stored (default `~/film_scans`). agx never creates it: if it's
  missing (say a network share isn't mounted) agx stops rather than start new IDs elsewhere.
  Create it once with `mkdir -p`.
- `SCANNER`: the `scanimage` device (default: the first one `scanimage -L` lists).
- `SCAN_OPTS`: the options that select the film/transparency unit. The default,
  `--source TPU8x10 --film-type "Positive Film"`, is for the `epson2` backend. For other scanners
  look up the equivalents with `scanimage -d DEVICE --help`.
- `LENS`, `CAMERA_35`: a default lens per camera, and a default camera for 35mm rolls.
- `FILMS`: your own films, stock -> box ISO, e.g. `FILMS[myfilm]=200`. agx ships a standard list
  (the `films` file: Ilford, Kentmere, Kodak, Fujifilm, Foma, Rollei, CineStill, Lomography) with
  each stock's box ISO from its datasheet; yours are added to it, and win if a name is in both.
  `--film` only takes listed films; `agx roll --new-film name=iso` adds one to your config.
  `agx films` lists them all.

The environment variables `AGX_DIR` and `AGX_SCANNER` override the config.

## Scanning a roll: `agx roll`

```sh
agx roll --camera rb67 --format 645 --title candid-portraits --film kentmere400 --ei 1600 \
            --dev id11 --shot 2026-11 --mount glass
```

1. Proposes the next roll ID (e.g. `0007`): confirm, and write it on the negative sleeve.
2. Scans a 75 dpi preview and shows it fullscreen in feh (press `q` to close it; without feh the
   path is printed). Check that strips all run the same way, in roll order, clear of the edges and
   each other, then confirm, or answer `r` to preview again after moving the film. `--no-preview`
   skips this.
3. Scans the whole bed at 2400 dpi (B&W; `--colour` for colour), about 13 min. With `--res proof`
   it scans at 600 dpi instead (about 2 min) as `<id>_checkNN.tif`: a contact sheet that catalogues
   a roll cheaply. A full scan later with `--id` joins the same roll; proof scans aren't split.
4. Takes the scan's pixel hash (see below) and adds the scan to `roll.json`.
5. Recompresses the raw with lossless deflate, keeping it only if the pixel hash is unchanged
   (about 40% smaller).
6. Embeds the full record in the TIFF (see Metadata), again verified by the pixel hash.
7. Writes a 6000 px JPEG proof, which gets the record too.

Another bed of the same roll: run it again with `--id 0007` (camera, format, film and EI must match).

If a scan fails or is interrupted, nothing is left of it, so a new roll's ID is offered again.
`agx roll` exits non-zero if the raw is kept but its metadata or proof failed; the
message says what to run.

### One neg in high res: `--frame`

```sh
agx roll --id 0012 --frame 23 --mount holder
```

For a keeper from a roll that's already in the archive. `--frame` is the edge number printed on
the neg (`23`, `23a`), which is how you'll find it in the sleeve; it stays separate from the
positional numbers of split frames (`0012-07`). The roll's details come from its `roll.json`.
Put one neg on the bed: the preview finds it and shows the box it will scan (red, 5 mm margin);
confirm, or `r` to preview again after moving it, or give `--area L,T,W,H` in mm yourself. It
scans just that box at `FRAME_DPI` (default 3200; the V750 resolves about 2300 dpi, so more
mostly makes bigger files) to `<id>_e23_scan01.tif`, with a proof, full metadata (edge number,
area, dpi) and a pixel hash, and prints an estimated paper grade for B&W. For a keeper, flatness
and focus height (a holder) matter more than dpi.

`--ei` is the speed you shot at (EI), not the film's ISO. The box ISO comes from the film list and
the push is worked out from the two, so `agx ls` shows e.g. `1600 (+2)`.

`--mount` (required) records how the film sat on the bed for that scan: `glass` (bare on the
glass), `sleeve` (in its sleeve page) or `holder`. `agx ls` shows it, so rolls worth
re-scanning in a holder are easy to find.

Formats: `35`, `645`, `6x6`, `6x7`, `6x9`.

Options: `--dev` (optional), `--shot 2026 | 2026-11 | 2026-10..2026-11` (optional, stored as
EDTF `2026-10/2026-11`), `--lens 65mm[,127mm]` (optional; default from `LENS` in the config),
`--old-label 4.1` (a number written on the sleeve before you used roll IDs).

## Archive layout

Flat, one folder per roll, named `<id>_<camera>_<title>`. The ID is a 4-digit running number with
no meaning, the same number as on the sleeve, so negative and files always match. Everything
descriptive lives in the files' metadata, so names never need changing when a detail is corrected.
`_` separates fields, `-` joins words inside a field.

```
film_scans/
  0006_rb67_candid-portraits/
    0006_scan01.tif          raw full-bed scan: the preservation master
    0006_scan01_proof.jpg    6000 px proof
    0006_scan01_split.jpg    where agx-split put the frame boxes
    0006_frames/0006-07.tif  frame 7 (+ 0006-07_proof.jpg); "0006-07" is the frame's ID
    roll.json  scan.log
```

- `roll.json`: the roll's index: schema, id, camera, title, shot, format, film, iso, ei, dev, lens,
  colour, old_label, scans (file, preset, scanned, mount, pixels, frames, crops). `agx ls` shows `res`:
  `proof` if a roll has only 600 dpi scans so far. `agx reindex [NNNN]`
  rebuilds it from the raw scans' embedded records.
- `agx fix 0010 --film kodak-400tx` (also `--title`, `--camera`, `--format`, `--ei`, `--dev`,
  `--shot`, `--lens`, `--old-label`): corrects a roll's details everywhere at once: `roll.json`, the
  folder name, and every file's embedded record (raw scans and frames on a copy, swapped in only if
  the pixel hash is unchanged), and logs the change in `scan.log`. Refuses to touch a raw scan
  that no longer matches its pixel hash.
- `agx ls [-lhtSr] [--camera C] [DIR]`: table of all rolls, in DIR if given (another archive),
  otherwise the configured one. Flags work like `ls`: `-l` adds each roll's
  size and last scan, `-h` human-readable sizes, `-t` newest scan first, `-S` largest first, `-r`
  reverses; combine them (`agx ls -lht`). `agx verify`: checks that every raw scan is there
  and matches its pixel hash, and every file's embedded record against `roll.json` (run it after
  any disk trouble).
- Pixel hash: the SHA-256 of the image's shape and decoded pixels, not of the file, taken as the
  scan comes off the scanner. Correcting metadata or recompressing doesn't change it; any change
  to the image does, so it proves a raw scan is the one scanned however often its record is
  corrected. `agx-meta hash FILE` prints it; by hand:
  `{ for k in width height bands format; do vipsheader -f $k F; done | paste -sd' '; vips rawsave F /dev/stdout; } | sha256sum`.

## Metadata

Like a DICOM file, every file describes itself: each raw scan, frame and proof carries the full
record of everything above it (roll, scan, frame) as XMP, written by `agx-meta`.

- Standard fields photo apps read: `dc:title`, `dc:identifier` (`0006_scan01`, `0006-07`),
  `dc:subject` (film, developer, format, camera), EXIF `Model` (camera), `LensModel`,
  `ExposureIndex` and `ISO` (the EI, with `SensitivityType` = exposure index), and `CreateDate`
  (when it was scanned).
- The `filmscan` namespace (`https://github.com/CMonnin/filmscan/ns/1.0/`; agx was called filmscan,
  and the namespace keeps that name so files already written stay valid): a schema version, a
  UUID per file (kept through corrections, new for a rescan) and the complete record as JSON,
  including the box ISO and push, where a frame was cut from (scan and crop) and what a proof
  was made from.
- Dates are never more precise than known. The shot date is EDTF (`2019`, `2026-11`,
  `2019/2020`, `2026?`) in `dcterms:created`, and its start at the same precision in
  `photoshop:DateCreated`. Raw scans and frames have no EXIF `DateTimeOriginal`, which would need a
  made-up day and time. Proofs, as access copies, do get one (the start of the shot date) so photo
  apps sort them by when they were shot; their record marks it as approximate.
- `agx-meta show FILE` prints a file's record.
- Frames are numbered by position, in reading order: vertical strips left to right with frames top
  to bottom; horizontal strips top to bottom with frames left to right. Lay strips in roll order
  so this matches the roll. A second bed's frames continue the numbering.

## Scripts

- `agx`: `roll`, the archive commands above, and `preview` (a 75 dpi look at the bed, not
  archived). Every scan goes into the archive through `roll`. Run `agx --help`. When a scan
  finishes or fails it shows a desktop popup via `notify-send`, if available.
- `agx-area`: finds a single neg on a preview and draws the box to scan (used by `--frame`).
- `agx-positive`: inverts a raw 16-bit negative scan into a levelled 6000 px `_proof.jpg`
  (`--tiff` also writes a full-size 16-bit positive; it isn't kept by default because it can be rebuilt
  from the raw). Levels are set once for the whole image: the black point is the film base (65535 if
  the base clips like the empty bed), and the white point is the densest film, ignoring the empty bed
  and opaque holder or tape (< 256). Frames that differ a lot in exposure get poor levels on a
  full-bed proof; split them for per-frame levels. Colour negatives: each channel is measured from
  its own film base (removing the orange mask), the channels are balanced so the image's median
  density matches (grey world), and a common white point at the 95th percentile of image density
  with a gentle curve sets the tones. Good enough to judge pictures, not colour-accurate: use
  darktable's negadoctor for real colour work.
- `agx-split`: cuts a full-bed scan into one TIFF per frame (+ a per-frame proof) and writes
  `<scan>_split.jpg` with the boxes drawn in; `--dry-run` writes only that. In a roll folder it reads
  the format from `roll.json`, writes `<id>_frames/<id>-NN.tif`, and records the frame count.
  Frame numbers run on across beds, so splitting a bed again is refused if its frame count
  changes and a later bed is already split. Run it
  when you need frame files. Strips may run top to bottom or left to right (as in a 35mm sleeve
  page; it works out which, `--orient v|h` overrides), all the same way, with bed or sleeve showing
  between them; when it can't see the gaps between frames it cuts each strip evenly, which works if
  the frames are evenly spaced. Crops aren't deskewed.
- Paper grade estimate: `agx-split` also prints an estimated paper grade for each B&W
  frame and keeps them in `<id>_frames/grades.txt`; `agx-positive --grade-only FRAME.tif`
  prints one for any frame. It's the frame's density range (thinnest shadows to densest
  highlights, 1st/99th percentile of the inner 80%) matched to Ilford Multigrade's ranges
  (00 = 1.8 ... 2 = 1.1 ... 5 = 0.5). A starting point for test strips, not a reading: it's
  marked uncalibrated until `DENSITY_SCALE` (the scanner may not read density linearly; scan a
  step tablet to measure it) or `GRADE_OFFSET` (your enlarger and paper; a condenser head prints
  about half to one grade harder) is set in the config.
- `holder/`: OpenSCAD model of a 3D-printable film holder for the V750's 8x10 film area (untested).

## Scanning tips

Measured on an Epson V750; other scanners will differ in the details.

- Take the reflective mat out of the lid for film. Take strips out of their sleeves to scan.
- Film goes **shiny base side down** on the glass. Otherwise the scan is mirrored; fix it with
  `agx-positive --flip`.
- Lay strips all the same way (top to bottom, or left to right as in a 35mm sleeve page), about
  1 cm below the top (reference-arrow) edge, a few mm apart and clear of the side edges. The V750's
  8x10 film area is 203 x 254 mm: three 120 strips across; a 645 roll (16 frames) needs two beds.
  35mm: strips of 6 (~230 mm) just fit lengthwise, five across, so a 36-exposure roll (6 strips)
  needs two beds. 35mm curls more: weight the strip ends so they lie flat.
- The film lamp warms up for about 30 s before the first scan.
- `--focus` has no measurable effect; only the physical film height changes focus.
- `--brightness` is rejected at 16-bit depth. Expect the film base to read close to 65535.
- A full-res B&W bed (2400 dpi) takes about 13 min: 0.9 GB raw, about 0.5 GB after compression.

## License

MIT, see [LICENSE](LICENSE).
