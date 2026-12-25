#!/usr/bin/env bash
# pack.sh — the NuGet package of Wasmecto: dist/nupkg/Wasmecto.<version>.nupkg
#
#   bash build/pack.sh [version]        # default: 0.1.0-preview
#
# FSharp.Wasm.Interop and FSharp.Wasm.Core are dependencies at the same version (a release of the base library comes first).  With FSHARP_WASM_CORE_DIR (a checkout of fsharp-wasm-core) a version that is not
# released yet is restored from a pack of that checkout in a feed of its own.  Nothing is published; a release uploads what this makes.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/dist/nupkg"
VERSION="${1:-0.1.0-preview}"
rm -rf "$OUT"; mkdir -p "$OUT"
CORE="${FSHARP_WASM_CORE_DIR:-$ROOT/../fsharp-wasm-core}"
if [[ -f "$CORE/FSharp.Wasm.Core/FSharp.Wasm.Core.fsproj" ]]; then
  FEED="$ROOT/dist/core-feed"; rm -rf "$FEED"
  for p in Core Interop; do dotnet pack "$CORE/FSharp.Wasm.$p/FSharp.Wasm.$p.fsproj" -c Release -p:Version="$VERSION" -o "$FEED" --nologo -v q; done
  export RestoreAdditionalProjectSources="$FEED"
fi
dotnet pack "$ROOT/src/Wasmecto.fsproj" -c Release -p:Version="$VERSION" -p:FSharpWasmCoreAsDependency=true -o "$OUT" --nologo -v q
ls -1 "$OUT"
