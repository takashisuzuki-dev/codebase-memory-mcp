#!/usr/bin/env bash
# From the repository root, with Node.js and tree-sitter 0.25.4 on PATH:
# tools/tree-sitter-c/regenerate.sh /path/to/tree-sitter-c-0.24.1
# Then run scripts/security-vendored.sh --update and run scripts/test.sh --suites parse_coverage.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
upstream=${1:?expected the tree-sitter-c v0.24.1 source directory}
version=$(tree-sitter --version)
if [[ "$version" != 'tree-sitter 0.25.4' && "$version" != 'tree-sitter 0.25.4 '* ]]; then
    echo "Expected tree-sitter 0.25.4, found $version" >&2
    exit 1
fi
mkdir -p "$root/build"
work=$(mktemp -d "$root/build/tree-sitter-c.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
cp "$upstream/grammar.js" "$upstream/tree-sitter.json" "$work/"
cd "$work"
sha256sum -c <<'HASHES'
6011bb9c3e1ebb6f56197377846ecbd3c3a83840aa2686543411467e19148860  grammar.js
c750191a1bc866b349bb58764ce3a53e2276fd55d4a94e4a448876f9d1266806  tree-sitter.json
HASHES
mv grammar.js upstream.js
patch -o grammar.js upstream.js < "$here/grammar.patch"
tree-sitter generate --abi 15
cp src/parser.c "$root/internal/cbm/vendored/grammars/c/parser.c"
