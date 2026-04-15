const std = @import("std");

pub const Command = union(enum) {
    connect: ConnectConfig,
    listen: ListenConfig,
};

pub const CommonFlags = struct {
    verbose: bool = false,
};

pub const ConnectConfig = struct {
    host: []const u8,
    port: u16,
    flags: CommonFlags = .{},
};

pub const ListenFlags = struct {
    verbose: bool = false,
    keep_open: bool = false,
};

pub const ListenConfig = struct {
    host: []const u8,
    port: u16,
    flags: ListenFlags = .{},
};

pub const Config = struct {
    command: Command,
};
