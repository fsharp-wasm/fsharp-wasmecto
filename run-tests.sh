#!/usr/bin/env bash
# Compile Wasmecto's own tests with the fsharp-wasm compiler and run them in Node.
#
#   ./run-tests.sh
#
# The compiler is the .NET tool of .config/dotnet-tools.json (FW_WASM names another); the base library is a package (FwVersion, Directory.Build.targets).  The runner of the suites is
# tests/Wasm/run.mjs of a checkout of fsharp-wasm: FSHARP_WASM_DIR says where it is (default: next to this repository).  `wasm-tools` is used when it is on the PATH.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FSHARP_WASM_DIR="${FSHARP_WASM_DIR:-$HERE/../fsharp-wasm}"
OUT="$HERE/dist"
[ -f "$FSHARP_WASM_DIR/tests/Wasm/run.mjs" ] || { echo "the runner tests/Wasm/run.mjs is not at $FSHARP_WASM_DIR (set FSHARP_WASM_DIR to a checkout of fsharp-wasm)" >&2; exit 2; }

cd "$HERE"
dotnet tool restore > /dev/null
# the compiler wants the reference assemblies of the project references on disk
echo "==> Building the project references (reference assemblies)..."
dotnet build src/Wasmecto.fsproj -c Release --nologo -v q

echo "==> Compiling Wasmecto and its tests with fsharp-wasm..."
rm -rf "$OUT"
${FW_WASM:-dotnet fsharp-wasm} "$HERE/tests/WasmTests.fsproj" --outDir "$OUT" --noCache

WASM="$(ls "$OUT"/*.wasm | head -1)"
command -v wasm-tools >/dev/null && wasm-tools validate "$WASM" --features gc

echo "==> Running $(basename "$WASM") in Node..."
node "$FSHARP_WASM_DIR/tests/Wasm/run.mjs" "$WASM"
