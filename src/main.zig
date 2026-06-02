const std = @import("std");

pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();

    const allocator = arena.allocator;

    // 2. Initialize the HTTP Client
    var client = std.http.Client{ .allocator = allocator };
    defer client.deinit();

    // 3. Parse the hardcoded URL
    const uri = try std.Uri.parse("http://example.com");

    // 4. Prepare the Request
    // The client needs a buffer to store incoming HTTP headers.
    var server_header_buffer: [4096]u8 = undefined;
    var req = try client.open(.GET, uri, .{
        .server_header_buffer = &server_header_buffer,
    });
    defer req.deinit();

    // 5. Send the Request and Wait for the Response
    try req.send();
    try req.finish();
    try req.wait();

    // 6. Read the Response Body
    // We allocate a dynamic string (slice of bytes) to hold the body.
    const body = try req.reader().readAllAlloc(allocator, 1024 * 1024 * 5); // Max 5MB
    defer allocator.free(body);

    // 7. Print the Output
    // `{s}` is the format specifier for a string (byte slice).
    std.debug.print("Status: {d}\n\n", .{req.response.status});
    std.debug.print("{s}\n", .{body});
}
