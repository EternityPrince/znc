const config = @import("../app/config.zig");
const std = @import("std");

pub fn connect(allocator: std.mem.Allocator, cfg: config.ConnectConfig) !std.net.Stream {
    return try std.net.tcpConnectToHost(allocator, cfg.host, cfg.port);
}
