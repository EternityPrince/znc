const std = @import("std");
const config = @import("config.zig");
const tcp_client = @import("../net/tcp_client.zig");
const tcp_listen = @import("../net/tcp_listen.zig");
const pump = @import("../io/pump.zig");
const print = @import("../diag/print.zig");

pub fn run(allocator: std.mem.Allocator, cfg: config.Config) !void {
    switch (cfg.command) {
        .connect => |c| {
            print.connecting(c.flags.verbose, c.host, c.port);
            var stream = try tcp_client.connect(allocator, c);
            defer stream.close();

            const writer_thread = try std.Thread.spawn(.{}, stdinWorker, .{&stream});
            defer writer_thread.detach();

            try pump.socketToStdout(&stream);
            print.closed(c.flags.verbose);
        },
        .listen => |c| {
            var server = try tcp_listen.listen(c);
            defer server.deinit();

            print.listening(c.flags.verbose, c.host, c.port, c.flags.keep_open);

            if (c.flags.keep_open) {
                while (true) {
                    try handleAcceptedConnection(&server, c.flags.verbose);
                }
            } else {
                try handleAcceptedConnection(&server, c.flags.verbose);
            }
        },
    }
}

fn handleAcceptedConnection(server: *std.net.Server, verbose: bool) !void {
    var conn = try server.accept();
    defer conn.stream.close();
    print.accepted(verbose);
    try runDuplex(&conn.stream, verbose);
    print.closed(verbose);
}

fn runDuplex(stream: *std.net.Stream, verbose: bool) !void {
    const writer_thread = try std.Thread.spawn(.{}, stdinWorker, .{ stream, verbose });
    defer writer_thread.detach();

    try pump.socketToStdout(stream);
}

fn stdinWorker(stream: *std.net.Stream, verbose: bool) void {
    pump.stdinToSocket(stream) catch |err| {
        print.ioError(verbose, "stdin->socket", err);
    };
}
