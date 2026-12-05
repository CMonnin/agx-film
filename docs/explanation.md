# Explanation

**The raw scan is the master.** The archive keeps the 16-bit negative of the whole bed exactly as
scanned: not inverted, cropped or levelled. Inversion and cropping are judgements, and tools
improve; proofs, frames and positives can all be rebuilt from the raw, so none of them is
precious. That's also why agx doesn't auto-split, deskew or trim the bed.

**IDs mean nothing.** A roll is `0007`, the same number as on its sleeve. A date or camera in the
ID would need changing when it turns out wrong, and the sleeve would stop matching. The folder name
carries camera and title for browsing, but agx finds rolls by ID, and `agx fix` renames the folder.
The layout is flat because any grouping is a query (`agx ls --camera rb67`).

**Every file describes itself.** Like DICOM, each raw scan, frame and proof carries the whole
record as XMP. Files travel (a proof sent to someone, a scan restored without its folder) and
still say what they are. `roll.json` is a quick index, rebuilt from the files by `agx reindex`.

**Hash pixels, not files.** agx recompresses raws and rewrites their metadata on every correction,
which changes a file hash each time. The pixel hash is taken once as the scan comes off the
scanner and survives both, so it proves the image is still the one scanned. Every write to a raw
is done on a copy and swapped in only if the hash matches.

**Dates no more precise than known.** "November 2026" stored as `2026-11-01 00:00:00` looks like a
known date forever. agx stores EDTF (`2026-11`, `2019/2020`) and gives no EXIF
`DateTimeOriginal` to masters. Proofs get one, marked approximate, so photo apps sort them.

**EI, not ISO.** `--ei` is what you shot at, required even at box speed so a missing value means
unknown. The box ISO comes from the film list (datasheet values: Delta 3200 is ISO 1000), and the
push is worked out from the two.

**Proofs as density.** Film and paper work in density (log of light stopped), so agx-positive
inverts as density from the film base, which keeps the highlights that a linear inversion squeezes
to white. Proofs are for choosing frames, not final images; colour ones especially.

**The grade estimate is uncalibrated** until you tell it about your scanner (`DENSITY_SCALE`) and
your enlarger and paper (`GRADE_OFFSET`). It measures the negative, not your intent: a starting
point for the first test strip.
