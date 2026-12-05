# agx

*AgX: silver halide, the light-sensitive crystals in film and photographic paper.*

Scan film on a flatbed scanner and keep an orderly archive of it: one folder per roll, the raw
16-bit scan as the preservation master, a pixel hash that proves it unchanged, and JPEG proofs.

It drives any [SANE](http://www.sane-project.org/) scanner with a transparency unit through
`scanimage`. It was built on an Epson Perfection V750 (`epson2` backend), and its defaults suit
that scanner; for another, set the scanner's film options in the config (see
[Configuration](docs/reference/configuration.md)).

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

## Quick start

```sh
mkdir -p ~/film_scans          # the archive; agx never creates it
agx roll --camera rb67 --format 6x7 --title harbour-walk \
         --film hp5 --ei 400 --dev id11 --shot 2026-11 --mount glass
agx-split ~/film_scans/0001_rb67_harbour-walk/0001_scan01.tif
agx ls
```

`agx roll` proposes a roll ID to write on the sleeve, shows a preview to check placement, scans
the whole bed at 2400 dpi, records the scan's pixel hash, compresses it losslessly, embeds the
roll's full record in it as XMP and writes a JPEG proof. `agx-split` cuts it into frames.

## Documentation

- [Tutorial](docs/tutorial.md): your first roll, start to finish
- [How-to](docs/how-to.md): multi-bed rolls, single negs, corrections, verifying, other scanners
- [Reference](docs/reference.md): configuration, archive layout, metadata, scripts, scanning tips
- [Explanation](docs/explanation.md): why the archive works the way it does

`holder/` has an OpenSCAD model of a 3D-printable film holder for the V750's 8x10 film area
(untested).

## License

MIT, see [LICENSE](LICENSE).
