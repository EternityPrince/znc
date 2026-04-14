const std = @import("std");
const config = @import("../app/config.zig");

pub fn parseArgs(args: []const [:0]u8) !config.Config {
    if (!validateArgs(args)) return error.InvalidArgs;
    const command = args[1];

    if (std.mem.eql(u8, command, "connect")) {
        return try connectCommandCreate(args[2], args[3]);
    }

    if (std.mem.eql(u8, command, "listen")) {
        if (args.len == 4) return try listenCommandCreate(args[2], null);
        return try listenCommandCreate(args[3], args[2]);
    }
    return error.UnknownCommand;
}

fn connectCommandCreate(host_text: []const u8, port_text: []const u8) !config.Config {
    return config.Config{ .command = .{ .connect = .{
        .port = try parsePort(port_text),
        .host = host_text,
    } } };
}

fn listenCommandCreate(port_text: []const u8, host: ?[]const u8) !config.ListenConfig {
    if (host == null) {
        return config.ListenConfig{ .host = .{ .local_host = "localhost" }, .port = try parsePort(port_text) };
    } else {
        return config.ListenConfig{ .host = .{ .other_host = host }, .port = try parsePort(port_text) };
    }
}

fn parsePort(port_text: []const u8) !u16 {
    const port = std.fmt.parseInt(u16, port_text, 10) catch {
        return error.InvalidPort;
    };

    if (port == 0) return error.InvalidPort;

    return port;
}

fn validateArgs(args: []const [:0]u8) bool {
    if (args.len != 4) return false;
    if (args[2].len == 0) return false;
    return true;
}
