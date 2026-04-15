const std = @import("std");

fn verbose(enabled: bool, comptime fmt: []const u8, args: anytype) void {
    if (!enabled) return;
    std.debug.print(fmt ++ "\n", args);
}

pub fn connecting(enabled: bool, host: []const u8, port: u16) void {
    verbose(enabled, "connecting to {s}:{d}", .{ host, port });
}

pub fn listening(enabled: bool, host: []const u8, port: u16, keep_open: bool) void {
    verbose(enabled, "listening on {s}:{d} keep_open={}", .{ host, port, keep_open });
}

pub fn accepted(enabled: bool) void {
    verbose(enabled, "accepted connection", .{});
}

pub fn closed(enabled: bool) void {
    verbose(enabled, "connection closed", .{});
}

pub fn ioError(enabled: bool, where: []const u8, err: anyerror) void {
    verbose(enabled, "{s}: {}", .{ where, err });
}
