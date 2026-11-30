#!/bin/sh
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
css="$repo_root/src/readtheorg/css/readtheorg.css"

declaration() {
    awk -v selector="$1" -v property="$2" '
        !in_rule {
            line = $0
            sub(/^[[:space:]]*/, "", line)
            sub(/[[:space:]]*$/, "", line)
            if (line == selector " {") {
                in_rule = 1
            }
            next
        }
        /^[[:space:]]*}/ {
            exit
        }
        {
            line = $0
            sub(/^[[:space:]]*/, "", line)
            if (index(line, property ":") == 1) {
                sub(/^[^:]*:[[:space:]]*/, "", line)
                sub(/;[[:space:]]*$/, "", line)
                print line
                exit
            }
        }
    ' "$css"
}

assert_declaration() {
    selector=$1
    property=$2
    expected=$3
    actual=$(declaration "$selector" "$property")
    if [ "$actual" != "$expected" ]; then
        printf 'Expected %s %s: %s; got: %s\n' \
            "$selector" "$property" "$expected" "$actual" >&2
        exit 1
    fi
}

assert_declaration "code" "background" "#fff"
assert_declaration "code" "border" "1px solid #e1e4e5"
assert_declaration ".org-src-container code" "background" "transparent"
assert_declaration ".org-src-container code" "border" "0"
assert_declaration ".org-src-container code" "color" "inherit"
assert_declaration ".org-src-container code" "font-family" "inherit"
assert_declaration ".org-src-container code" "font-size" "inherit"
assert_declaration ".org-src-container code" "max-width" "none"
assert_declaration ".org-src-container code" "overflow-x" "visible"
assert_declaration ".org-src-container code" "padding" "0"
assert_declaration ".org-src-container code" "white-space" "inherit"

printf 'ReadTheOrg source-block code CSS test passed.\n'
