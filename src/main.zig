const std = @import("std");
const http_client = @import("http_client.zig");

fn run(io: std.Io, allocator: std.mem.Allocator, url_string: []const u8) !void {
    var client = http_client.ZurlClient{};
    defer client.deinit();

    var response = try client.execute(io, allocator, .{ .url_string = url_string });

    var decompress_buffer: [std.compress.flate.max_window_len]u8 = undefined;
    var transfer_buffer: [64]u8 = undefined;
    var decompress: std.http.Decompress = undefined;

    const reader = response.readerDecompressing(&transfer_buffer, &decompress, &decompress_buffer);

    var aw = std.Io.Writer.Allocating.init(allocator);
    defer aw.deinit();

    if (response.head.status.class() == .success) {
        _ = try reader.streamRemaining(&aw.writer);
        std.debug.print("{s}", .{aw.written()});
    } else {
        std.debug.print("request failed: {?s}", .{response.head.status.phrase()});
    }
}

pub fn main(init: std.process.Init) !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    const args = try init.minimal.args.toSlice(allocator);

    if (args.len < 2) {
        std.debug.print("zurl: try 'zurl --help' or 'zurl --manual' for more information", .{});
        return;
    }

    try run(init.io, allocator, args[1]);
}

test "run: empty URL returns error" {
    const result = run(
        std.testing.io,
        std.testing.allocator,
        "",
    );
    _ = result catch return;
    return error.UnexpectedSuccess;
}

test "run: malformed URL returns error" {
    const result = run(
        std.testing.io,
        std.testing.allocator,
        "not-a-url",
    );
    _ = result catch return;
    return error.UnexpectedSuccess;
}

test "run: invalid host returns error" {
    const result = run(
        std.testing.io,
        std.testing.allocator,
        "http://this-domain-does-not-exist-12345.invalid",
    );
    _ = result catch return;
    return error.UnexpectedSuccess;
}
