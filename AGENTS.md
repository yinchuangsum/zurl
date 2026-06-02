# AGENTS.md

## Build & Run

- `zig build`          — compile (output to `zig-out/bin/zurl`)
- `zig build run`      — build + run (no args)
- `zig build run -- <url>` — build + run with URL argument
- `zig build test`     — run tests

## Architecture

- Single-file Zig CLI: `src/main.zig`
- Minimum Zig version: **0.16.0** (declared in `build.zig.zon`)
- Uses `std.http.Client` for HTTP GET; ArenaAllocator for memory

## Conventions

- No linter/formatter config — use `zig fmt`
- `zig-out/`, `.zig-cache/` are build artifacts (gitignored)
