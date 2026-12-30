#!/bin/sh
set -eu

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp "$(dirname "$0")/../tools.sh" "$tmp/"
cd "$tmp"
mkdir Base.lproj sample.lproj
printf '"%s" = "source";\n' A B C D > Base.lproj/Menu.strings

check_percent() {
    expected=$1
    shift
    printf '"%s" = "translated";\n' "$@" > sample.lproj/Menu.strings
    actual=$(sh tools.sh percent sample)
    if [ "$actual" != "$expected" ]; then
        echo "Keys $*: expected $expected, got $actual" >&2
        exit 1
    fi
    sh tools.sh all-percent | grep -Fx "sample: $expected" > /dev/null
}

check_percent 100.00% A C D B
check_percent 75.00% C D A
