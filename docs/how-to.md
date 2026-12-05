# How-to

**A roll that needs two beds** (645, 36 exp 35mm): scan the second bed with the first's ID and the
same camera, format, film and EI. Split the beds in order; frame numbers continue.

```sh
agx roll --id 0007 --camera rb67 --format 645 --title harbour-walk --film hp5 --ei 400 --mount glass
```

**Catalogue a roll quickly**: `--res proof` scans at 600 dpi in about 2 min. A full scan later
with `--id` joins the same roll.

**One neg in high res**: put it on the bed alone (in a holder if you can) and give its edge number.
Roll details come from `roll.json`.

```sh
agx roll --id 0012 --frame 23 --mount holder
```

**Bad split**: try `--dry-run` first. Wrong strip direction: `--orient v|h`. Frames cut mid-image
means it couldn't see the gaps and cut evenly; space the strips out and rescan. Mirrored:
`--flip`, and lay the film base side down next time.

**Correct a roll**: `agx fix 0010 --film trix400` (also `--title`, `--camera`, `--format`, `--ei`,
`--dev`, `--shot`, `--lens`, `--old-label`). Lost `roll.json`: `agx reindex 0010`.

**A film not on the list**: `agx roll --new-film myfilm=200 ...` (the box ISO) adds it to your
config and uses it.

**After disk trouble**: `agx verify`. `PIXELS CHANGED` or `raw scan missing`: restore from backup.
`metadata out of date`: `agx-meta sync DIR`. Check a backup with `AGX_DIR=/path agx verify`.

**A scan failed**: nothing is kept and the same ID is offered again; rerun it. If agx exits
non-zero after the scan, the raw is kept and the message says what to run.

**Another scanner**: set `SCANNER` and `SCAN_OPTS` in the config (find them with
`scanimage -d DEVICE --help`; read film as a positive), then test with `agx preview`.

**Calibrate the grade estimate**: set `DENSITY_SCALE` from a scanned step tablet, and
`GRADE_OFFSET` from the grades your prints actually needed (positive if they needed harder paper).

**Edit a frame**: open the raw `<id>-NN.tif` in darktable (negadoctor) or RawTherapee (Film
Negative). `agx-positive FILE --tiff` writes a 16-bit positive if you want one; run
`agx-meta sync DIR` afterwards, as it rewrites the proof.
