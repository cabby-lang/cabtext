#!/bin/sh
# CabText's tests:
#
#  1. the colours on their own (tests/syntax.cby): each language's parts,
#     the same as tests/syntax.expected;
#  2. its window, run by a script with no screen: a file opened, typed
#     in and saved; Ctrl+Z and Ctrl+Y; Enter keeping the indent; Tab and
#     Shift+Tab on lines chosen; finding; going to a line; a new file saved
#     as (the save dialog); printing (a pretend lp); what's not saved kept
#     when the window closes, and offered back; and pictures of it.
#
#   tests/run.sh ./cabtext [where-to-put-the-pictures]
set -eu
# (the Cabby style's look, whatever this computer's is: tests/look)
export CABBY_LOOK="$(cd "$(dirname "$0")" && pwd)/look"

TEXT=${1:-./cabtext}
case $TEXT in /*) ;; *) TEXT=$PWD/$TEXT ;; esac
SHOTS=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
fail() { echo "FAIL: $*"; [ -f "$WORK/out" ] && cat "$WORK/out"; exit 1; }
ok() { echo "ok   $*"; }
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }

# ---- 1. the colours
cabby "$HERE/syntax.cby" >"$WORK/syntax" 2>&1 || fail "tests/syntax.cby: $(cat "$WORK/syntax")"
diff -u "$HERE/syntax.expected" "$WORK/syntax" || fail "a language's parts read differently"
ok "the colours: Cabby, C, shell, config, HTML, Markdown, JSON, CSS, diffs, Makefiles, Python, plain text"

# ---- 2. its window
export HOME=$WORK/home XDG_RUNTIME_DIR=$WORK LANG=C.UTF-8
mkdir -p "$HOME"
run() { CABBY_GUI_SCRIPT="wait 200; $1 wait 100; close" "$TEXT" "$2" >"$WORK/out" 2>&1 || fail "it ran: $1"; }

F=$HOME/notes.md
printf '# Notes\n\nSome **bold** and `code`.\n' >"$F"
run "press-key Ctrl+End; text  More.; $(shot typed) press-key Ctrl+s;" "$F"
[ "$(sed -n 3p "$F")" = 'Some **bold** and `code`. More.' ] || fail "typed at the end and saved: $(cat "$F")"
ok "a file opened, typed in at its end, saved"

run "press-key Ctrl+End; text abc; text def; press-key Ctrl+z; press-key Ctrl+s;" "$F"
[ "$(sed -n 3p "$F")" = 'Some **bold** and `code`. More.' ] || fail "Ctrl+Z: what was typed taken out: $(cat "$F")"
run "press-key Ctrl+End; text xyz; press-key Ctrl+z; press-key Ctrl+y; press-key Ctrl+s;" "$F"
[ "$(sed -n 3p "$F")" = 'Some **bold** and `code`. More.xyz' ] || fail "Ctrl+Y: put back: $(cat "$F")"
ok "Ctrl+Z (a word typed, undone together) and Ctrl+Y"

C=$HOME/hello.cby
printf 'int main {\n\tif true {\n\t\tprintln 1\n\t}\n\treturn 0\n}\n' >"$C"
run "press-key Down; press-key Down; press-key End; press-key Return; text println 2; press-key Ctrl+s;" "$C"
[ "$(sed -n 4p "$C")" = "$(printf '\t\tprintln 2')" ] || fail "Enter: the indent kept: $(cat -A "$C")"
ok "Enter keeps the line's indent"

run "press-key Down; press-key Shift+Down; press-key Tab; press-key Ctrl+s;" "$C"
[ "$(sed -n 2p "$C")" = "$(printf '\t\tif true {')" ] && [ "$(sed -n 3p "$C")" = "$(printf '\t\t\tprintln 1')" ] ||
	fail "Tab: the lines chosen indented: $(cat -A "$C")"
run "press-key Down; press-key Shift+Down; press-key Shift+Tab; press-key Ctrl+s;" "$C"
[ "$(sed -n 2p "$C")" = "$(printf '\tif true {')" ] || fail "Shift+Tab: taken back: $(cat -A "$C")"
ok "Tab and Shift+Tab on the lines chosen"

run "press-key Ctrl+f; text RETURN; press-key Return; press-key Escape; text give; press-key Ctrl+s;" "$C"
grep -q "give 0" "$C" || fail "Ctrl+F: found (any case), chosen, typed over: $(cat "$C")"
run "press-key Ctrl+g; text 7; press-key Return; text // the end; press-key Ctrl+s;" "$C"
[ "$(sed -n 7p "$C")" = "// the end}" ] || fail "Ctrl+G: to line 7: $(cat "$C")"
ok "finding (Ctrl+F) and going to a line (Ctrl+G)"

S=$HOME/saved-as.txt
run "text a new file; press-key Ctrl+s; wait 50; pick $S; wait 50; $(shot new-saved)" ""
[ "$(cat "$S")" = "a new file" ] || fail "a new file: the save dialog, then saved where chosen: $(cat "$S" 2>&1)"
ok "a new file saved as, through the save dialog"

# printing: what's shown printed (a copy), through a pretend lp
mkdir -p "$WORK/bin"
printf '#!/bin/sh\ncase "$1" in -e) echo Office ;; -d) echo "system default destination: Office" ;; esac\n' >"$WORK/bin/lpstat"
printf '#!/bin/sh\necho "$@" >>"$LP_LOG"\nfor A in "$@"; do F="$A"; done\ncp "$F" "$LP_COPY"\necho "request id is Office-1 (1 file(s))"\n' >"$WORK/bin/lp"
chmod +x "$WORK/bin/lpstat" "$WORK/bin/lp"
(LP_LOG=$WORK/lp.log LP_COPY=$WORK/printed PATH=$WORK/bin:$PATH run "press-key Ctrl+End; text  (unsaved); press-key Ctrl+p; wait 100; $(shot printing) press-key Return; wait 100;" "$F") || exit 1
grep -q "cabtext-print-notes.md" "$WORK/lp.log" 2>/dev/null || fail "Ctrl+P: sent to lp: $(cat "$WORK/lp.log" 2>&1)"
grep -q "(unsaved)" "$WORK/printed" || fail "printed as it is, not as it was saved: $(cat "$WORK/printed")"
ok "printing (Ctrl+P): what's shown, through the print dialog"

# what's not saved: kept as it's typed, and offered back when it's opened again
run "press-key Ctrl+End; text  Not saved yet; wait 2000;" "$F"
ls "$HOME/.local/share/cabtext/unsaved/"*.txt >/dev/null 2>&1 || fail "what's not saved, kept"
grep -q "Not saved yet" "$F" && fail "kept, but not saved over the file"
# (Restore, on the offer at the top: at 750 82 in the test look)
run "wait 100; $(shot offered) press 1 750 82; wait 100; press-key Ctrl+s;" "$F"
grep -q "Not saved yet" "$F" || fail "offered back, Restore, saved: $(cat "$F")"
ls "$HOME/.local/share/cabtext/unsaved/"*.txt >/dev/null 2>&1 && fail "saved: the kept copy gone"
ok "what's not saved kept as it's typed, offered back, restored"

# pictures, of a Cabby file and a C file
if [ -n "$SHOTS" ]; then
	run "wait 100; press-key Down; press-key Shift+Down; $(shot cabby)" "$C"
	printf '#include <stdio.h>\n\n/* says hello */\nint main(void)\n{\n\tprintf("hello %%d\\n", 42);\n\treturn 0;\n}\n' >"$HOME/hello.c"
	run "wait 100; $(shot c)" "$HOME/hello.c"
fi
echo "all passed"
