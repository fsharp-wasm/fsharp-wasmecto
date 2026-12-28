# fsharp-wasmecto

<!-- status -->
[Status of every repository](https://fsharp-wasm.github.io/status/)
<!-- /status -->

<!-- platform -->
> **Part of the [fsharp-wasm platform](https://fsharp-wasm.github.io/projects/)**: tests. Builds on the compiler ([fsharp-wasm](https://github.com/fsharp-wasm/fsharp-wasm)). Used by [core](https://github.com/fsharp-wasm/fsharp-wasm-core), [fsharp-wasm](https://github.com/fsharp-wasm/fsharp-wasm).
> [All projects](https://fsharp-wasm.github.io/projects/) · [Roadmap](https://fsharp-wasm.github.io/docs/roadmap/) · [Tests](https://fsharp-wasm.github.io/tests/) · [Benchmarks](https://fsharp-wasm.github.io/benchmarks/) · [Live demos](https://fsharp-wasm.github.io/demos/)

**An Expecto-style test framework in F#, compiled to WebAssembly GC.** Tests are written with `testList` / `test` and run *inside* a WebAssembly GC engine, so
a test of the base library is checked in the environment where the library runs, not only under .NET.

```fsharp
open Wasmecto
open System.Collections.Generic

let tests =
    testList "Stack<T>" [
        testCase "Push / Pop LIFO" <| fun () ->
            let s = Stack<int>()
            s.Push 1; s.Push 2
            Expect.equal (s.Pop()) 2 "pop 2"
            Expect.equal (s.Pop()) 1 "pop 1"
    ]
```

## Why

[fsharp-wasm-core](https://github.com/fsharp-wasm/fsharp-wasm-core) is the F# base library of programs compiled by
[fsharp-wasm](https://github.com/fsharp-wasm/fsharp-wasm). A test that passes under .NET but fails as WebAssembly would be worse than none, and Expecto itself needs reflection, threads
and async. Wasmecto is a small subset (about 470 lines) that needs none of them; the design is in [docs/WASMECTO-SPEC.md](docs/WASMECTO-SPEC.md).

| file | what it is |
|---|---|
| `src/DSL.fs`, `src/Types.fs` | `testList`, `testCase` (and `test`), pending and focused variants; the test and result types |
| `src/Expect.fs` | the assertions (`Expect.equal`, …) |
| `src/Runner.fs`, `src/ExnState.fs` | the runner and its exception state |
| `runtime/test-runner.js` | a host that instantiates the module, runs it and exits with the number of failures |
| `tests/` | tests of the base library: Dictionary, Math, Stack, StringBuilder |

## Status

**Preview (0.2.x), small on purpose.** `bash run-tests.sh` compiles the framework and its 36 tests with the compiler and runs them as WebAssembly GC in Node: 36 of 36 passed on 2026-12-28 (28 s, compiler 0.2.3-preview); CI runs it on every push (`pinned` and `latest` leg). The base library's suites (`fsharp-wasm-core`), the shop, the accounting grid and the Zambia connectors are written with it and run under .NET and as WebAssembly GC. What it does not have, by design: reflection, threads and `async` (the subset is about 470 lines), so no test discovery by attribute, no parallel runs and no async tests; a test is a value built by `testList` and `testCase`.

## Contributing

Welcome. [CONTRIBUTING](https://github.com/fsharp-wasm/.github/blob/develop/CONTRIBUTING.md) is the organisation's guide and [AGENTS.md](AGENTS.md) says how the platform is worked on (the compiler comes first: a fault found here
is fixed in the compiler, not worked around here).

- **Run the tests:** `bash run-tests.sh` compiles Wasmecto's own tests with the compiler (a checkout of fsharp-wasm next to this one) and runs them in Node.
- **A good first contribution:** An assertion helper that Expecto has and this lacks. Issues labelled [`good first issue`](https://github.com/fsharp-wasm/fsharp-wasmecto/labels/good%20first%20issue) are the places to start.
- **A change** goes to `develop` as a pull request, with a test that fails without it. Open an issue first for anything larger than a fix.

## License

[Apache License 2.0](LICENSE); see [NOTICE](NOTICE).
