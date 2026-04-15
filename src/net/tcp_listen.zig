const std = @import("std");
const config = @import("../app/config.zig");

pub fn listen(cfg: config.ListenConfig) !std.net.Server {
    const adress = try std.net.Address.resolveIp(cfg.host, cfg.port);
    return adress.listen(.{ .reuse_address = true });
}
