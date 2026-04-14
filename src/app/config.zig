const std = @import("std");

pub const Command = union(enum) {
    connect: ConnectConfig,
    listen: ListenConfig,
};

pub const ConnectConfig = struct {
    host: []const u8,
    port: u16,
};

pub const ListenHost = union(enum) {
    local_host: []const u8,
    other_host: []const u8,

    pub fn otherHostValidate(self: ListenHost) bool {
        if (self.other_host == null) return false;
        if (!std.mem.containsAtLeast([]u8, self.other_host, 4, '.')) return false;
        return true;
    }
};

pub const ListenConfig = struct {
    host: ListenHost,
    port: u16,
};

pub const Config = struct {
    command: Command,
};
