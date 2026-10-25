# agnostic-translate

Multi-language translation package for Emacs.

Auto-detects the source language of your text and translates it into every
language in your configured list at once, using the [`claude`](https://docs.anthropic.com/en/docs/claude-cli)
CLI as the backend.

Everything lives in one [`table-view`](https://github.com/rails-to-cosmos/table-view)
buffer, `*agnostic-translate*`: each translation is a row, with a column for
the detected source language, one column per target language, and an agent
comment. Rows accumulate for the session.

```
Translations — model: claude default
sort: unsorted (^)    +:new  w:copy  RET:copy  o:view  a:+lang  d:-lang  M:model

| Source  | English   | Dutch     | Spanish   | Russian      | Comment      |
|---------+-----------+-----------+-----------+--------------+--------------|
| English | Peppa Pig | Peppa Pig | Peppa Pig | Свинка Пеппа | Proper noun. |
| Dutch   | dog       | hond      | perro     | собака       | Common noun. |
```

The language list is seeded from your system locale and X11 keyboard
layouts, managed from the buffer itself (`a` / `d`), and persisted through
`customize`.

## Requirements

- Emacs 28.1+
- [`table-view`](https://github.com/rails-to-cosmos/table-view) on `load-path`
- The [`claude`](https://docs.anthropic.com/en/docs/claude-cli) CLI on
  `PATH`, authenticated.

## Installation

### MELPA

Once available on MELPA:

```elisp
(use-package agnostic-translate
  :ensure t
  :bind ("C-c t" . agnostic-translate))
```

### Manual

Clone `agnostic-translate` and its `table-view` dependency, then add both to
your `load-path`:

```elisp
(add-to-list 'load-path "/path/to/table-view")
(add-to-list 'load-path "/path/to/agnostic-translate")
(require 'agnostic-translate)
```

## Usage

`M-x agnostic-translate` opens the session buffer. With an active region it
translates the region immediately; otherwise it opens a capture buffer for
you to compose input.

Add more translations at any time with `+`, which opens an Org-capture-style
buffer. Type (multi-line is fine), then `C-c C-c` to translate or `C-c C-k`
to cancel. A `⏳` placeholder row appears while `claude` runs and fills in
when it finishes.

### Keys in the results buffer

| Key           | Action                                             |
|---------------|----------------------------------------------------|
| `+`           | Compose a new translation (capture buffer)         |
| `w` / `RET`   | Copy the cell at point                             |
| `o`           | Open the whole row, pretty-printed (`view-mode`)   |
| `a` / `d`     | Add / remove a language column                     |
| `M`           | Set the model (shown in the title line)            |
| `n` / `p`     | Next / previous row                                |
| `f` / `b`     | Next / previous column                             |
| `^`           | Sort by the column at point (repeat toggles order) |
| `/`           | Filter by substring, or narrow to marked rows      |
| `m` / `u` / `U` | Mark / unmark / unmark all rows                  |
| `g`           | Revert — clear filter/narrow                        |
| `q`           | Quit the window                                    |

Navigation, sorting, filtering, and marking come from `table-view`; see its
README for the full set.

### Capture buffer keys

| Key       | Action        |
|-----------|---------------|
| `C-c C-c` | Translate     |
| `C-c C-k` | Cancel        |

### Commands

| Command                                | Purpose                                   |
|----------------------------------------|-------------------------------------------|
| `agnostic-translate`                   | Open the session buffer / translate region |
| `agnostic-translate-capture`           | Compose input for a new translation       |
| `agnostic-translate-add-language`      | Add a language column                     |
| `agnostic-translate-remove-language`   | Remove a language column                  |
| `agnostic-translate-set-default-model` | Choose the `claude` model                 |

## Configuration

```elisp
;; The languages you translate into. The source is auto-detected; its own
;; column shows the original text. Defaults derive from $LANG and
;; `setxkbmap -query' layouts. Also editable from the buffer with a / d.
(setq agnostic-translate-languages '("English" "Russian" "German"))

;; The claude model (nil = claude's default). Set it from the buffer with M.
(setq agnostic-translate-model "claude-sonnet-4-6")
```

`agnostic-translate-model-choices` lists the models offered by `M`, and
`agnostic-translate-all-languages` the languages offered by `a`. The face
`agnostic-translate-header-face` styles the capture header line. All are
customizable via `M-x customize-group RET agnostic-translate RET`.

## Development

```sh
make lint     # package-lint (auto-installs from MELPA)
make compile  # byte-compile with warnings as errors
make          # both (mirrors CI)
```

Byte-compiling needs `table-view` on `load-path` (e.g.
`make compile EMACS='emacs -L /path/to/table-view'`).

## License

See file headers.

## Local package installation

With the sibling `elpa` checkout available, `make package` builds the declared
release, `make install-emacs` installs it into `~/.emacs.d`, and `make check-emacs`
checks its build receipt. Override `ELPA_TOOLS`, `EMACS`, or `EMACS_CONFIG` as needed.
Normal installs require a clean checkout. `DEV=1` permits working changes and
same-version replacements. Restart Emacs after updates.

The Lisp header owns the version and dependencies; `packages.json` selects files.
Local installation and publication use the same shared artifact builder.
