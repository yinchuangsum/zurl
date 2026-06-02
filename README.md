# zurl

A minimal HTTP client written in Zig, similar to `curl`.

## Prerequisites

- [Zig](https://ziglang.org/) **0.16.0** or later

## Build

```
zig build
```

The binary will be at `zig-out/bin/zurl`.

## Usage

```
# Build and run in one step
zig build run -- https://example.com

# Or run directly after building
zig-out/bin/zurl https://example.com
```

## License

MIT
