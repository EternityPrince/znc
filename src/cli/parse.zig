const std = @import("std");
const config = @import("../app/config.zig");

pub const Cursor = struct {
    args: []const [:0]u8,
    index: usize = 0,

    fn peek(self: *const Cursor) ?[]const u8 {
        if (self.done()) return null;
        return self.args[self.index];
    }

    fn next(self: *Cursor) ?[]const u8 {
        const arg = self.peek() orelse return null;
        self.index += 1;
        return arg;
    }

    fn done(self: *const Cursor) bool {
        return self.index >= self.args.len;
    }
};

pub fn parseArgs(argv: []const [:0]u8) !config.Config {
    if (argv.len < 2) return error.InvalidArgs;

    var cur = Cursor{ .args = argv[1..] };
    const verbose = try parseGloabalFlags(&cur);
    const command = cur.next() orelse return error.InvalidArgs;

    if (std.mem.eql(u8, command, "connect")) {
        return parseConnect(&cur, verbose);
    }

    if (std.mem.eql(u8, command, "listen")) {
        return parseListen(&cur, verbose);
    }

    return error.UnknownCommand;
}

fn parseGloabalFlags(cur: *Cursor) !bool {
    var verbose = false;
    while (true) {
        const arg = cur.peek() orelse break;

        if (std.mem.eql(u8, arg, "--")) {
            _ = cur.next();
            break;
        }

        if (std.mem.eql(u8, arg, "--verbose") or std.mem.eql(u8, arg, "-v")) {
            _ = cur.next();
            verbose = true;
            continue;
        }

        if (isFlag(arg)) return error.UnknownFlag;
        break;
    }
    return verbose;
}

fn parseConnect(cur: *Cursor, verbose: bool) !config.Config {
    const host = try requirePositional(cur);
    const port = try requirePositional(cur);
    try ensureDone(cur);

    return .{ .command = .{
        .connect = .{
            .host = host,
            .port = try parsePort(port),
            .flags = .{ .verbose = verbose },
        },
    } };
}

fn parseListen(cur: *Cursor, verbose: bool) !config.Config {
    var keep_open = false;
    while (true) {
        const arg = cur.peek() orelse break;

        if (std.mem.eql(u8, arg, "--")) {
            _ = cur.next();
            break;
        }

        if (std.mem.eql(u8, arg, "-k") or std.mem.eql(u8, arg, "--keep-open")) {
            _ = cur.next();
            keep_open = true;
            continue;
        }

        if (isFlag(arg)) return error.UnknownFlag;
        break;
    }

    const first = try requirePositional(cur);
    const maybe_second = cur.next();
    var host: []const u8 = "127.0.0.1";
    var port_text: []const u8 = undefined;

    if (maybe_second) |maybe| {
        if (isFlag(maybe)) return error.UnknownFlag;
        host = first;
        port_text = maybe;
    } else {
        port_text = first;
    }
    try ensureDone(cur);

    return .{
        .command = .{
            .listen = .{
                .port = try parsePort(port_text),
                .host = host,
                .flags = .{
                    .verbose = verbose,
                    .keep_open = keep_open,
                },
            },
        },
    };
}

fn requirePositional(cur: *Cursor) ![]const u8 {
    const arg = cur.next() orelse return error.InvalidArgs;
    if (isFlag(arg)) return error.InvalidArgs;
    return arg;
}

fn ensureDone(cur: *const Cursor) !void {
    if (!cur.done()) return error.InvalidArgs;
}

fn isFlag(arg: []const u8) bool {
    return std.mem.startsWith(u8, arg, "-") and !std.mem.eql(u8, arg, "-");
}

fn parsePort(port_text: []const u8) !u16 {
    const port = std.fmt.parseInt(u16, port_text, 10) catch {
        return error.InvalidPort;
    };
    if (port == 0) return error.InvalidPort;
    return port;
}
