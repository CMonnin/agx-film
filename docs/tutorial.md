# Tutorial: your first roll

Scan one roll of B&W negatives into a new archive and cut it into frames. Install agx first (see
the [README](../README.md)) and check `scanimage -L` lists your scanner.

1. Create the archive (agx never creates it):

   ```sh
   mkdir -p ~/film_scans
   ```

2. Take the reflective mat out of the lid. Lay the strips on the glass **shiny base side down**,
   all running top to bottom, in roll order from the left, about 1 cm below the top edge and a few
   mm apart.

3. Scan:

   ```sh
   agx roll --camera rb67 --format 6x7 --title harbour-walk \
            --film hp5 --ei 400 --dev id11 --shot 2026-11 --mount glass
   ```

   Accept the proposed ID (`0001`) and write it on the sleeve. Check the preview, close it with
   `q`, press Enter. The scan takes about 13 minutes.

4. Look at what it wrote:

   ```sh
   agx ls
   ls ~/film_scans/0001_rb67_harbour-walk/
   ```

   `0001_scan01.tif` is the raw negative of the whole bed (the file you keep), `_proof.jpg` a
   positive to look at, `roll.json` the roll's index, `scan.log` its history.

5. Cut it into frames:

   ```sh
   agx-split ~/film_scans/0001_rb67_harbour-walk/0001_scan01.tif
   ```

   Open `0001_scan01_split.jpg` to check the boxes. Frames are in `0001_frames/` as `0001-NN.tif`
   with a proof each; B&W frames also get a paper grade estimate.

6. Every file carries the roll's record, and `agx verify` checks nothing has changed:

   ```sh
   agx-meta show ~/film_scans/0001_rb67_harbour-walk/0001_frames/0001-03_proof.jpg
   agx verify
   ```
