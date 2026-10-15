# filmscan

Film scanning with the Epson Perfection V750 (SANE `epson2` backend; it reports as "GT-X900").
Scans land on `bighog:/mnt/torgaddon/film_scans/<date>_<roll>/`.

- `filmscan`: `scanimage` presets (contact sheets, frames, preview). Run `filmscan --help`.
- `filmscan-positive`: inverts a raw 16-bit negative scan into a levelled positive TIFF + JPEG.
  Contact presets run it automatically. Levels are set once for the whole image: the black point is
  the film base (65535 if the base clips like the empty bed), and the white point is the densest film,
  ignoring the empty bed and opaque holder or tape (< 256). Frames that differ a lot in exposure need
  a per-frame scan for good levels.

When a scan finishes or fails, `filmscan` shows a desktop popup via `notify-send` (dunst on bspwm).
The success popup includes how long the scan took. Contact presets notify after the positive conversion finishes.
Previews and argument errors don't notify. Without `notify-send` (e.g. over SSH), it skips the popup.

## Install

```sh
sudo pacman -S sane python-numpy libvips libnotify
ln -s ~/homelab/hosts/bigdaddy/filmscan/filmscan ~/.local/bin/
ln -s ~/homelab/hosts/bigdaddy/filmscan/filmscan-positive ~/.local/bin/
```

## Notes

- Take the reflective mat out of the lid for film.
- Film goes **shiny base side down** on the glass. Otherwise the scan is mirrored; fix it with `filmscan-positive --flip`.
- Keep strips about 1 cm below the top (reference-arrow) edge. The 8x10 film area is 203 x 254 mm.
- The film lamp warms up for about 30 s before the first scan.
- `--focus` has no measurable effect; only the physical film height changes focus.
- `--brightness` is rejected at 16-bit depth. Expect the film base to read close to 65535.
- A full-res B&W contact sheet (`contact-full-bw`, 2400 dpi) takes about 13 min and is about 0.9 GB raw.
