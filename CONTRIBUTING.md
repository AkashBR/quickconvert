# Contributing

## Adding a format

Add one line to `formats.conf`:

```
key|sips format|extension|Menu label|extensions to skip
```

Then `./install.sh`. That is the whole change — the Quick Action, the menu
entry and the CLI subcommand are all generated from that line.

The `sips format` value has to be one your macOS `sips` supports. Check with:

```sh
sips --help 2>&1 | grep -A2 'format$'
```

## Working on the conversion logic

All of it lives in `src/core.zsh`. It is embedded verbatim into each
generated Quick Action, so two rules apply:

1. **No `<` or `&` characters.** The script is inlined into plist XML.
   `src/build.sh` fails the build if you add one. Use `2>/dev/null`
   instead of `2>&1`, and `if` blocks instead of `&&`.
2. **Never modify or delete the input file.** Converted files are written
   beside the original, and an existing file is never overwritten.

## Before opening a PR

```sh
make lint    # shellcheck
make test    # build + validate every generated bundle
```

CI runs both, plus a real conversion round-trip on a macOS runner.
