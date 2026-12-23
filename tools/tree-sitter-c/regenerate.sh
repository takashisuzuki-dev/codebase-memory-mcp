#!/usr/bin/env bash
# From the repository root, with Node.js and tree-sitter 0.27.3 on PATH:
# Use unmodified tree-sitter-c master at d15369af3cb6031badc69eb02c809f5894bd6234.
# tools/tree-sitter-c/regenerate.sh /path/to/tree-sitter-c
# Then run scripts/security-vendored.sh --update and run scripts/test.sh --suites parse_coverage.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
upstream=${1:?expected the tree-sitter-c d15369a source directory}
version=$(tree-sitter --version)
if [[ "$version" != 'tree-sitter 0.27.3' && "$version" != 'tree-sitter 0.27.3 '* ]]; then
    echo "Expected tree-sitter 0.27.3, found $version" >&2
    exit 1
fi
mkdir -p "$root/build"
work=$(mktemp -d "$root/build/tree-sitter-c.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
cp "$upstream/grammar.js" "$upstream/tree-sitter.json" "$work/"
cd "$work"
sha256sum -c <<'HASHES'
845c4d13cb9b8fb1995b964765834f5704480e9af1a83415efc4b42e1cc94b3b  grammar.js
9a823f24385fbb5fa06e52c258c726449c4e417a4476306589b6dcfaf9b831ee  tree-sitter.json
HASHES
mv grammar.js upstream.js
patch -o grammar.js upstream.js < "$here/grammar.patch"
tree-sitter generate --abi 15
cp src/parser.c "$root/internal/cbm/vendored/grammars/c/parser.c"
