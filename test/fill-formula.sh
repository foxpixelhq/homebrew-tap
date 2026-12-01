#!/bin/bash
# Test of script/fill-formula with a fake tarball. Prints "ok" lines and exits 1 on the first failure.
set -uo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }
fresh() { cp "$root/Formula/bulbboard.rb" "$work/f.rb"; }

printf 'not really a tarball' > "$work/bulbboard-1.2.3.tgz"
want="$(shasum -a 256 "$work/bulbboard-1.2.3.tgz" | awk '{print $1}')"

# 1. The default: the GitHub Release URL with the tarball's version, and its sha256.
fresh
"$root/script/fill-formula" "$work/bulbboard-1.2.3.tgz" --formula "$work/f.rb" > /dev/null || fail "default run failed"
grep -qx '  url "https://github.com/foxpixelhq/bulbboard/releases/download/v1.2.3/bulbboard-1.2.3.tgz"' "$work/f.rb" || fail "url not filled"
grep -qx "  sha256 \"$want\"" "$work/f.rb" || fail "sha256 not filled"
diff <(grep -v '^  url \|^  sha256 ' "$work/f.rb") <(grep -v '^  url \|^  sha256 ' "$root/Formula/bulbboard.rb") > /dev/null || fail "a line other than url and sha256 changed"
echo "ok  fills the release URL and the sha256, and nothing else"

# 2. A file:// URL for a local test.
fresh
"$root/script/fill-formula" "$work/bulbboard-1.2.3.tgz" --url "file://$work/bulbboard-1.2.3.tgz" --formula "$work/f.rb" > /dev/null || fail "--url run failed"
grep -qx "  url \"file://$work/bulbboard-1.2.3.tgz\"" "$work/f.rb" || fail "file:// url not set"
echo "ok  --url sets a file:// URL"

# 3. Refusals: the formula must stay as it was.
fresh
before="$(shasum "$work/f.rb")"
cp "$work/bulbboard-1.2.3.tgz" "$work/other.tgz"
"$root/script/fill-formula" "$work/other.tgz" --formula "$work/f.rb" > /dev/null 2>&1 && fail "accepted a tarball with a wrong name"
"$root/script/fill-formula" "$work/bulbboard-1.2.3.tgz" --url "file://$work/other.tgz" --formula "$work/f.rb" > /dev/null 2>&1 && fail "accepted a --url with another file name"
echo "0000  bulbboard-1.2.3.tgz" > "$work/bulbboard-1.2.3.tgz.sha256"
"$root/script/fill-formula" "$work/bulbboard-1.2.3.tgz" --formula "$work/f.rb" > /dev/null 2>&1 && fail "accepted a wrong .sha256 file"
[ "$(shasum "$work/f.rb")" = "$before" ] || fail "a refused run changed the formula"
echo "ok  refuses a wrong file name, a wrong --url name and a wrong .sha256 file, formula untouched"
