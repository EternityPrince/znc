const std = @import("std");
const config = @import("config.zig");
const tcp_client = @import("../net/tcp_client.zig");
const tcp_listen = @import("../net/tcp_listen.zig");
const pump = @import("../io/pump.zig");

pub fn run(allocator: std.mem.Allocator, cfg: config.Config) !void {
    switch (cfg.command) {
        .connect => |c| {
            var stream = try tcp_client.connect(allocator, c);
            defer stream.close();

            const writer_thread = try std.Thread.spawn(.{}, stdinWorker, .{&stream});
            defer writer_thread.detach();

            try pump.socketToStdout(&stream);
        },
        .listen => |c| {
            var server = try tcp_listen.listen(c);
            defer server.deinit();

            var conn = try server.accept();
            defer conn.stream.close();

            runDuplex(&conn.stream);
        },
    }
}

fn runDuplex(stream: *std.net.Stream) !void {
    const writer_thread = try std.Thread.spawn(.{}, stdinWorker, stream);
    defer writer_thread.detach();

    try pump.socketToStdout(stream);
}

fn stdinWorker(stream: *std.net.Stream) void {
    pump.stdinToSocket(stream) catch |err| {
        std.debug.print("stdin->socket error: {}\n", .{err});
    };
}
