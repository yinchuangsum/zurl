const std = @import("std");

pub const HttpRequest = struct { url_string: []const u8 };

pub const ZurlClient = struct {
    _client: std.http.Client = undefined,
    _req: std.http.Client.Request = undefined,

    pub fn execute(self: *ZurlClient, io: std.Io, allocator: std.mem.Allocator, request: HttpRequest) !std.http.Client.Response {
        self._client = std.http.Client{ .io = io, .allocator = allocator };

        // 3. Parse the hardcoded URL
        self._req = try self._client.request(.GET, try .parse(request.url_string), .{});

        try self._req.sendBodiless();

        return try self._req.receiveHead(&.{});
    }

    pub fn deinit(self: *ZurlClient) void {
        self._req.deinit();
        self._client.deinit();
    }
};
