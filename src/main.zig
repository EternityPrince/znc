const std = @import("std");
const parser = @import("cli/parse.zig");
const app = @import("app/run.zig");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer {
        const status = gpa.deinit();
        if (status == .leak) {
            std.debug.print("memory leaked\n", .{});
        }
    }

    const allocator = gpa.allocator();

    const argv = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, argv);

    const config = try parser.parseArgs(argv);

    try app.run(allocator, config);
}
