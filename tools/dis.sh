#!/bin/bash
# Usage: dis.sh <startVA hex> <endVA hex> [exe]  -- disassemble exact range, annotated
T="$(cd "$(dirname "$0")" && pwd)"; EXE="${3:-$T/../original/Festive Fun 98.scr}"; SYM="${SYM:-/dev/null}"
s=$((0x$1)); e=$((0x$2)); off=$((s-0x401000+0x400)); len=$((e-s))
tmp=$(mktemp); dd if="$EXE" of="$tmp.bin" bs=1 skip=$off count=$len 2>/dev/null
"$T/nasm/ndisasm.exe" -b 32 -o $s "$tmp.bin" > "$tmp.asm"; perl "$T/annotate.pl" "$EXE" "$tmp.asm" "$SYM"; rm -f "$tmp" "$tmp.bin" "$tmp.asm"
