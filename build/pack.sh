#!/usr/bin/env bash
# pack.sh — the NuGet package of Wasmecto: dist/nupkg/Wasmecto.<version>.nupkg
#
#   bash build/pack.sh [version] [--pinned]    # default: 0.1.0-preview
#
# FSharp.Wasm.Interop and FSharp.Wasm.Core are dependencies at one version, FwVersion (a release of the base library comes first): a release packs at its own version, --pinned (CI of a commit
# that is no release) leaves FwVersion at what Directory.Build.targets names, and an environment that sets FwVersion (tools/fw/latest.sh) wins over both.  A version that is not released yet (a
# dry run of a release) is restored from a feed: RestoreAdditionalProjectSources, which tools/fw/feed.sh of fsharp-wasm-core makes.  Nothing is published; a release uploads what this makes.
set -euo pipefail
# The libraries ask for the lowest FSharp.Core they work with (10.0.100), not the one of the SDK that packs them: the release of 0.2.0-preview was packed on a runner with SDK 11 and asked its
# consumers for FSharp.Core 11.0.102, which an application on SDK 10 does not have (a FileNotFoundException at run time, found 2026-12-25).  A property given on the command line reaches every
# project of the pack, the layers below included; it is not in Directory.Build.props because a build there would then mix projects of two FSharp.Core versions (the submodules' own).
FSCORE=(-p:FSharpCoreImplicitPackageVersion=10.0.100)
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/dist/nupkg"
VERSION="${1:-0.1.0-preview}"
rm -rf "$OUT"; mkdir -p "$OUT"
FW=()
[[ -n "${FwVersion:-}" || "${2:-}" == --pinned || $# -eq 0 ]] || FW=("-p:FwVersion=$VERSION")
dotnet pack "$ROOT/src/Wasmecto.fsproj" -c Release -p:Version="$VERSION" "${FW[@]}" "${FSCORE[@]}" -o "$OUT" --nologo -v q
ls -1 "$OUT"
