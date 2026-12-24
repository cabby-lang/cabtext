# CabText

A plain text editor for [Cabpatch](https://github.com/cabby-lang/cabpatch),
written in [Cabby](https://github.com/cabby-lang/cabby), in the same look as
[cabbar](https://github.com/cabby-lang/cabbar),
[CabRider](https://github.com/cabby-lang/cabrider) and the rest of the suite.

- **Coloured by its language's rules**: Cabby, C and C++, shell scripts,
  Python, JavaScript, CSS, JSON, HTML and XML, Markdown, config files
  (`.conf`, `.ini`, `.toml`, `.desktop`, `.service`...), YAML, Makefiles
  and diffs. The language is found from the file's name (or, for a script
  with no extension, its `#!` line); a click on its name at the bottom
  right goes through the others.
- **Line numbers**, the line you're on lit faintly, and where you are
  (line and column, how much is chosen) along the foot.
- **Open, Save and Print** through Cabby's own dialogs (the save dialog's
  name is picked, so typing replaces it). Print prints what you see,
  saved or not.
- **Nothing lost when the window closes**: what's changed and not saved is
  kept as you type (in `~/.local/share/cabtext/unsaved`), and opening the
  file again offers it back: **Restore** or **Discard**.

```
cabtext [FILE]
```

## The keys

| | |
|---|---|
| the arrows | move; with **Ctrl**, a word at a time; with **Shift**, choosing |
| **Home**, **End** | the line's start (its indent first) and end; with **Ctrl**, the file's |
| **Page Up**, **Page Down**, the wheel | a page, or a few lines, up and down |
| **Enter** | a new line, with the same indent as this one |
| **Tab**, **Shift+Tab** | a tab; with lines chosen, each indented, or its indent taken back |
| **Backspace**, **Delete** | a letter (with **Ctrl**, a word) before or after |
| **Ctrl+A** | everything |
| **Ctrl+C**, **Ctrl+X**, **Ctrl+V** | copy, cut, paste |
| **Ctrl+Z**, **Ctrl+Y** (or **Ctrl+Shift+Z**) | undo (a word typed at a time), redo |
| **Ctrl+F** | find (any case): **Enter** the next, **Shift+Enter** the one before, **Escape** done |
| **Ctrl+G** | go to a line |
| **Ctrl+N**, **Ctrl+O** | a new file, open one |
| **Ctrl+S**, **Ctrl+Shift+S** | save, save as |
| **Ctrl+P** | print |
| **Ctrl+plus**, **Ctrl+minus**, **Ctrl+0** | the text bigger, smaller, as set |

The mouse: a click puts the caret there, dragging chooses, **Shift** and a
click chooses up to there, a double click chooses a word.

## Settings

On Cabsettings' Programs page (or `~/.config/cabtext/settings`):

| | |
|---|---|
| `size` | the text's size (14) |
| `tab` | how many columns a tab is (4) |

## Building

```
make            # cabtext
make check      # type- and ownership-checked, and its style
make test       # the colours on their own, and the window run by a script
sudo make install
```

Needs Cabby 1.99.0 or newer.

## How it's made

`src/syntax.cby` reads a line into its parts (a word the language keeps, a
string, a comment, a number, a tag...) by the language's rules, carrying a
state from line to line for what goes on past a line's end (a comment, a
Markdown code block, an HTML tag). `src/cabtext.cby` is the window: the
text as a list of lines, drawn a part at a time in the look's colours,
only the lines on the screen, each line's state worked out as far as it's
needed and again from an edit on.
