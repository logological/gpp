#!/bin/sh
set -eu

# Check both diagnostics and the value of the line macro.
warning=$(printf '#undef x y\n' | ./gpp 2>&1)
case "$warning" in
    "stdin:1: warning: Extra argument to #undef ignored"*) ;;
    *) echo "Unexpected diagnostic: $warning" >&2; exit 1 ;;
esac

check_lines() {
    expected=$1
    shift
    actual=$(./gpp "$@" | tr -d '\r\n')
    if test "$actual" != "$expected"; then
        echo "Expected line numbers $expected, got $actual" >&2
        exit 1
    fi
}

printf '#line\n\n#line\n' | check_lines 13
printf '#line\n\n#line\n' | check_lines 13 -C
printf '<#line>\n<#line>\n' | check_lines 12 -H
printf '\\line\n\\line\n' | check_lines 12 -T

# The include starts on line 1 and must not consume the parent's newline.
inc=$(mktemp ./lines.XXXXXX)
trap 'rm -f "$inc"' EXIT
printf '#line\n#line' > "$inc"
printf '#include "%s"\n#line\n' "$inc" | check_lines 122
