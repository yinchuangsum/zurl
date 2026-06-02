const std = @import("std");

pub const HttpRequest = struct { url_string: []const u8 };

pub const ZurlClient = struct {
    client: std.http.Client = undefined,
    req: std.http.Client.Request = undefined,

    pub fn execute(self: *ZurlClient, io: std.Io, allocator: std.mem.Allocator, request: HttpRequest) !std.http.Client.Response {
        self.client = std.http.Client{ .io = io, .allocator = allocator };

        // 3. Parse the hardcoded URL
        self.req = try self.client.request(.GET, try .parse(request.url_string), .{});

        try self.req.sendBodiless();

        return try self.req.receiveHead(&.{});
    }

    pub fn deinit(self: *ZurlClient) void {
        self.req.deinit();
        self.client.deinit();
    }
};
