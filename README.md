# QuickConvert

Right-click any image in macOS Finder and convert it — HEIC to JPG, and seven
other formats. No app to launch, no upload to a sketchy website, no
dependencies: it drives `sips`, the converter that already ships with macOS.

```
Right-click  ->  Quick Actions  ->  Convert to JPEG
```

Select one file or four hundred. The converted files appear next to the
originals, and a notification tells you how many were done.

## Install

```sh
git clone https://github.com/AkashBR/quickconvert.git
cd quickconvert
./install.sh
```

That builds the Quick Actions, drops them in `~/Library/Services`, and
refreshes Finder so they appear immediately.

Only want some of them?

```sh
./install.sh jpeg png          # just these two
```

To remove everything:

```sh
./uninstall.sh
```

## Formats

| Menu entry | Extension | Notes |
|---|---|---|
| Convert to JPEG | `.jpg` | quality 95 by default, configurable |
| Convert to PNG | `.png` | lossless |
| Convert to HEIC | `.heic` | macOS 11+ |
| Convert to TIFF | `.tiff` | |
| Convert to PDF | `.pdf` | one image per PDF |
| Convert to GIF | `.gif` | |
| Convert to BMP | `.bmp` | |
| Convert to JPEG 2000 | `.jp2` | |

Any format `sips` can read works as **input** — HEIC, HEIF, PNG, JPEG, TIFF,
GIF, BMP, PSD, RAW files from most cameras. So this does PNG to JPG and HEIC
to PNG just as happily as the HEIC to JPG case it was written for.

## Behaviour worth knowing

- **Originals are never touched.** Nothing is modified, nothing is deleted.
- **Nothing is overwritten.** If `photo.jpg` already exists you get
  `photo-1.jpg`, then `photo-2.jpg`.
- **Already-converted files are skipped**, so running "Convert to JPEG" on a
  folder of mixed HEICs and JPGs only does the work that is needed.
- **Metadata is preserved** as far as `sips` preserves it — EXIF, including
  capture date and camera, survives. Orientation is applied correctly.

## Command line

The installer also puts a `quickconvert` command in `~/.local/bin`:

```sh
quickconvert jpeg ~/Downloads/*.HEIC
quickconvert png screenshot.tiff
```

Add `~/.local/bin` to your `PATH` if it is not there already.

## Configuration

Create `~/.config/quickconvert.conf`:

```sh
QUALITY=80        # JPEG quality, 1-100. Default 95.
```

It is sourced as shell, and applies to both the Quick Actions and the CLI.

## Adding a format

One line in `formats.conf`, then `./install.sh`. See
[CONTRIBUTING.md](CONTRIBUTING.md).

## If the Quick Action does not appear

1. Open **System Settings > Keyboard > Keyboard Shortcuts > Services >
   Files and Folders** and make sure the "Convert to …" entries are ticked.
2. Log out and back in, or run `/System/Library/CoreServices/pbs -flush`.
3. Quick Actions only appear for files Finder recognises as images.

## How it works

Each Quick Action is an Automator *service* workflow — a small bundle
containing a `Run Shell Script` action. `src/build.sh` generates one bundle
per line of `formats.conf`, embedding `src/core.zsh` as the script body. There
is no compiled code and no binary: you can read every line of what gets
installed, and `make test` validates every generated bundle before it goes
anywhere near your Services folder.

## Why not ImageMagick?

You can, and it is more capable. But `sips` is already on every Mac, it
decodes Apple's HEIC variants without fuss, and it means this repo installs in
two seconds with nothing to download.

## Licence

MIT. See [LICENSE](LICENSE).
