const std = @import("std");

pub fn socketToStdout(stream: *std.net.Stream) !void {
    var buffer: [4096]u8 = undefined;
    const stdout = std.fs.File.stdout();

    while (true) {
        const n = try stream.read(buffer[0..]);
        if (n == 0) break;

        try stdout.writeAll(buffer[0..n]);
    }
}

pub fn stdinToSocket(stream: *std.net.Stream) !void {
    var buffer: [4096]u8 = undefined;
    const stdin = std.fs.File.stdin();

    while (true) {
        const n = try stdin.read(buffer[0..]);
        if (n == 0) break;

        try stream.writeAll(buffer[0..n]);
    }

    try std.posix.shutdown(stream.handle, .send);
}
