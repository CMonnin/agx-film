# filmscan

Film scanning with the Epson Perfection V750 (SANE `epson2` backend; it reports as "GT-X900").
Scans land on `bighog:/mnt/torgaddon/film_scans/` (override with `FILMSCAN_DIR`), one folder per roll.

The scans are proofs and an archive for darkroom printing: the raw 16-bit negative scan of the
whole bed is the archive and the editing source (darktable negadoctor); a JPEG positive is the
proof for picking what to print.

## Scanning a roll: `filmscan roll`

```sh
filmscan roll --camera rb67 --format 645 --title candid-portraits --film kentmere400 --ei 1600 \
            --dev id11 --shot 2026-11 --mount glass
```

1. Proposes the next roll ID (e.g. `0007`): confirm, and write it on the PrintFile sleeve.
2. Scans a 75 dpi preview and shows it fullscreen in feh (press `q` to close it). Check that strips all run the same way, in roll order,
   clear of the edges and each other, then confirm, or answer `r` to preview again after moving
   the film. `--no-preview` skips this.
3. Scans the whole bed at 2400 dpi (B&W; `--colour` for colour), about 13 min.
4. Tags the TIFF (ImageDescription) with the roll details and adds the scan to `roll.json`.
5. Recompresses the raw with lossless deflate, keeping it only if `tiffcmp` finds the pixels
   identical (about 40% smaller), then records its SHA-256 in `sha256sums`.
6. Writes a 6000 px JPEG proof.

`filmscan mf` is an older name for the same command.

Another bed of the same roll: run it again with `--id 0007` (camera, format, film and EI must match).

`--mount` (required) records how the film sat on the bed for that scan: `glass` (bare on the
glass), `sleeve` (in its PrintFile page) or `holder`. `filmscan ls` shows it, so rolls worth
re-scanning once there is a holder are easy to find.

Formats: `35`, `645`, `6x6`, `6x7`, `6x9`. For `35`, `--camera` defaults to `om-2`.

Options: `--dev` (optional), `--shot 2026 | 2026-11 | 2026-10..2026-11` (optional, stored as
EDTF `2026-10/2026-11`), `--lens 65mm[,127mm]` (default per camera: rb67 65mm, om-2 50mm),
`--old-label 4.1` (the number written on the sleeve before IDs).

## Archive layout

Flat, one folder per roll, named `<id>_<camera>_<title>`. The ID is a 4-digit running number with
no meaning, the same number as on the sleeve, so negative and files always match. Everything
descriptive lives in `roll.json`, so names never need changing when a detail is corrected.
`_` separates fields, `-` joins words inside a field.

```
film_scans/
  0006_rb67_candid-portraits-headshots/
    0006_scan01.tif          raw full-bed scan: the preservation master
    0006_scan01_proof.jpg    6000 px proof
    0006_scan01_split.jpg    where filmscan-split put the frame boxes
    0006_check01.tif         (older rolls) low-res placement check scan
    0006_frames/0006-07.tif  frame 7 (+ 0006-07_proof.jpg); "0006-07" is the frame's ID
    roll.json  sha256sums  scan.log
```

- `roll.json`: id, camera, title, shot, format, film, ei, dev, lens, colour, old_label, scans
  (file, preset, scanned, mount, frames). It's the source of truth; an index or print log is built from it.
- `filmscan fix 0010 --film kodak-400tx` (also `--title`, `--camera`, `--format`, `--ei`, `--dev`,
  `--shot`, `--lens`, `--old-label`): corrects a roll's details everywhere at once: `roll.json`, the
  folder name, and the raw TIFFs' tags (on a copy, swapped in only if `tiffcmp` finds the pixels
  unchanged), then renews `sha256sums` and logs the change in `scan.log`. Refuses if the checksums
  already fail.
- `filmscan ls [--camera C]`: table of all rolls. `filmscan verify`: checks every raw against
  `sha256sums` (run it after any disk trouble on bighog).
- Frames are numbered by position, in reading order: vertical strips left to right with frames top
  to bottom; horizontal strips top to bottom with frames left to right. Lay strips in roll order
  so this matches the roll. A second bed's frames continue the numbering.
- `~/Pictures/film_scans` links here. Import into darktable from one path only.

## Scripts

- `filmscan`: `roll` plus `scanimage` presets (contact sheets, frames, preview). Run `filmscan --help`.
  There's no film holder: film lies on the glass and every preset scans the 8x10 bed.
  Frame presets take an `--area` in mm measured from `filmscan preview`. Every scan is compressed
  and gets a proof as in steps 5–6 above (no checksum outside a roll folder).
- `filmscan-positive`: inverts a raw 16-bit negative scan into a levelled 6000 px `_proof.jpg`
  (`--tiff` also writes a full-size 16-bit positive; it isn't kept by default because it can be rebuilt
  from the raw). Levels are set once for the whole image: the black point is the film base (65535 if
  the base clips like the empty bed), and the white point is the densest film, ignoring the empty bed
  and opaque holder or tape (< 256). Frames that differ a lot in exposure get poor levels on a
  full-bed proof; split them for per-frame levels.
- `filmscan-split`: cuts a full-bed scan into one TIFF per frame (+ a per-frame proof) and writes
  `<scan>_split.jpg` with the boxes drawn in; `--dry-run` writes only that. In a roll folder it reads
  the format from `roll.json`, writes `<id>_frames/<id>-NN.tif`, and records the frame count. Manual, on demand: run it when you need frame files. Strips may run top to bottom or left to
  right (as in a 35mm PrintFile page; it works out which, `--orient v|h` overrides), all the same
  way, with bed or sleeve showing between them; when it can't see the gaps between frames it cuts each strip
  evenly, which works if the frames are evenly spaced. Crops aren't deskewed.
- `holder/`: OpenSCAD model of a 3D-printable film holder (not printed yet).

When a scan finishes or fails, `filmscan` shows a desktop popup via `notify-send` (dunst on bspwm).
The success popup includes how long the scan took. Previews and argument errors don't notify.
Without `notify-send` (e.g. over SSH), it skips the popup.

## Install

```sh
sudo pacman -S sane python-numpy libvips libtiff jq feh libnotify
ln -s ~/homelab/hosts/bigdaddy/filmscan/filmscan ~/.local/bin/
ln -s ~/homelab/hosts/bigdaddy/filmscan/filmscan-positive ~/.local/bin/
ln -s ~/homelab/hosts/bigdaddy/filmscan/filmscan-split ~/.local/bin/
```

## Notes

- Take the reflective mat out of the lid for film. Take strips out of their sleeves to scan.
- Film goes **shiny base side down** on the glass. Otherwise the scan is mirrored; fix it with `filmscan-positive --flip`.
- Lay strips all the same way (top to bottom, or left to right as in a 35mm PrintFile page), about 1 cm below the top (reference-arrow) edge, a few mm apart and
  clear of the side edges. The 8x10 film area is 203 x 254 mm: three 120 strips across; a 645 roll
  (16 frames) needs two beds. 35mm: strips of 6 (~230 mm) just fit lengthwise, five across, so a
  36-exposure roll (6 strips) needs two beds. 35mm curls more: weight the strip ends so they lie flat.
- The film lamp warms up for about 30 s before the first scan.
- `--focus` has no measurable effect; only the physical film height changes focus.
- `--brightness` is rejected at 16-bit depth. Expect the film base to read close to 65535.
- A full-res B&W bed (2400 dpi) takes about 13 min: 0.9 GB raw, about 0.5 GB after compression.
