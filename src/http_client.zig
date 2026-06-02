const std = @import("std");

pub const HttpRequest = struct { url_string: []const u8 };

pub const ZurlClient = struct {
    _client: ?std.http.Client = null,
    _req: ?std.http.Client.Request = null,

    pub fn execute(self: *ZurlClient, io: std.Io, allocator: std.mem.Allocator, request: HttpRequest) !std.http.Client.Response {
        self._client = std.http.Client{ .io = io, .allocator = allocator };
        const uri = try std.Uri.parse(request.url_string);
        self._req = try self._client.?.request(.GET, uri, .{});
        try self._req.?.sendBodiless();
        return try self._req.?.receiveHead(&.{});
    }

    pub fn deinit(self: *ZurlClient) void {
        if (self._req) |*req| req.deinit();
        if (self._client) |*c| c.deinit();
    }
};

test "execute: empty URL returns error" {
    var client = ZurlClient{};

    const result = client.execute(
        std.testing.io,
        std.testing.allocator,
        .{ .url_string = "" },
    );
    _ = result catch return;
    return error.UnexpectedSuccess;
}

test "execute: malformed URL returns error" {
    var client = ZurlClient{};

    const result = client.execute(
        std.testing.io,
        std.testing.allocator,
        .{ .url_string = "://missing-scheme" },
    );
    _ = result catch return;
    return error.UnexpectedSuccess;
}

test "execute: no-scheme URL returns error" {
    var client = ZurlClient{};

    const result = client.execute(
        std.testing.io,
        std.testing.allocator,
        .{ .url_string = "not-a-url" },
    );
    _ = result catch return;
    return error.UnexpectedSuccess;
}

test "execute: invalid host returns error" {
    var client = ZurlClient{};

    const result = client.execute(
        std.testing.io,
        std.testing.allocator,
        .{ .url_string = "http://this-domain-does-not-exist-12345.invalid" },
    );
    _ = result catch return;
    return error.UnexpectedSuccess;
}
