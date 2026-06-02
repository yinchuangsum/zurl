const std = @import("std");
const http_client = @import("http_client.zig");

pub fn main(init: std.process.Init) !void {
    const http = std.http;

    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();

    const allocator = arena.allocator();

    // 1. get arguments
    const args = try init.minimal.args.toSlice(allocator);

    if (args.len < 2) {
        std.debug.print("zurl: try 'zurl --help' or 'zurl --manual' for more information", .{});
    }

    // access arguments for url
    const arg_url_string = args[1];

    // validate args
    // todo

    // 2. execute http
    var client = http_client.ZurlClient{};
    var response: http.Client.Response = try client.execute(init.io, allocator, .{ .url_string = arg_url_string });
    defer client.deinit();

    // 3. process response
    var decompress_buffer: [std.compress.flate.max_window_len]u8 = undefined;
    var transfer_buffer: [64]u8 = undefined;
    var decompress: std.http.Decompress = undefined;

    const decompressed_body_reader = response.readerDecompressing(&transfer_buffer, &decompress, &decompress_buffer);

    var allocating_writer = std.Io.Writer.Allocating.init(allocator);
    defer allocating_writer.deinit();

    if (response.head.status.class() == .success) {
        _ = try decompressed_body_reader.streamRemaining(&allocating_writer.writer);

        std.debug.print("{s}", .{allocating_writer.written()});
    } else {
        std.debug.print("request failed: {?s}", .{response.head.status.phrase()});
    }
}
