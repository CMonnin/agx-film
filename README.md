# filmscan

Film scanning with the Epson Perfection V750 (SANE `epson2` backend; it reports as "GT-X900").
Scans land on `bighog:/mnt/torgaddon/film_scans/` (override with `FILMSCAN_DIR`).

The scans are proofs and an archive for darkroom printing: the raw 16-bit negative scan of the
whole bed is the archive and the editing source (darktable negadoctor); a JPEG positive is the
proof for picking what to print.

## Medium format: `filmscan mf`

```sh
filmscan mf --camera rb67 --format 645 --title nov_2026 --film kentmere400 --ei 1600 --dev id11
```

1. Scans a 75 dpi preview and shows it (feh). Check that no strip touches an edge or another strip,
   then confirm. `--no-preview` skips this.
2. Scans the whole bed at 2400 dpi (B&W; `--colour` for colour), about 13 min.
3. Tags the TIFF (ImageDescription) with the roll details and adds the scan to `roll.json`.
4. Recompresses the raw with lossless deflate, keeping it only if `tiffcmp` finds the pixels
   identical (about 40% smaller; empty bed costs almost nothing).
5. Writes a 6000 px JPEG proof (`_positive.jpg`).

Folder: `<camera>/<first scan date>_<title>_<format>_<film>_<ei>[_<dev>]/`, e.g.
`rb67/2026-12-02_nov_2026_645_kentmere400_1600_id11/`. `--format` is one of 645, 6x6, 6x7, 6x9;
`--ei` is the speed it was shot at (always given, even at box speed); `--dev` is optional. Text is
lowercased and spaces become `-`. Running `mf` again for the same roll (same camera, title,
format and film) adds `contact-full-bw_02.tif` to the same folder, even on a later day.

`roll.json` in each roll folder is the record of the roll (camera, format, title, film, ei, dev,
scans). It's the source of truth; anything else (an index, a print log) should be built from it.

## Scripts

- `filmscan`: `mf` plus `scanimage` presets (contact sheets, frames, preview). Run `filmscan --help`.
  There's no film holder: film lies on the glass and every preset scans the 8x10 bed.
  Frame presets take an `--area` in mm measured from `filmscan preview`. Every scan is compressed
  and gets a proof as in steps 4–5 above.
- `filmscan-positive`: inverts a raw 16-bit negative scan into a levelled 6000 px JPEG proof
  (`--tiff` also writes a full-size 16-bit positive; it isn't kept by default because it can be rebuilt
  from the raw). Levels are set once for the whole image: the black point is the film base (65535 if
  the base clips like the empty bed), and the white point is the densest film, ignoring the empty bed
  and opaque holder or tape (< 256). Frames that differ a lot in exposure get poor levels on a
  full-bed proof; split them for per-frame levels.
- `filmscan-split`: cuts a full-bed scan into one TIFF per frame (+ a per-frame proof) and writes
  `<scan>_split.jpg` with the boxes drawn in; `--dry-run` writes only that. Reads the format from
  `roll.json`. Manual, on demand: run it when you need frame files. It needs strips running top to
  bottom with bed showing between them; when it can't see the gaps between frames it cuts each strip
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
- Lay strips top to bottom, about 1 cm below the top (reference-arrow) edge, a few mm apart and
  clear of the side edges. The 8x10 film area is 203 x 254 mm: three 120 strips across; a 645 roll
  (16 frames) needs two beds.
- The film lamp warms up for about 30 s before the first scan.
- `--focus` has no measurable effect; only the physical film height changes focus.
- `--brightness` is rejected at 16-bit depth. Expect the film base to read close to 65535.
- A full-res B&W bed (2400 dpi) takes about 13 min: 0.9 GB raw, about 0.5 GB after compression.
