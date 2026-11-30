const std = @import("std");

pub fn getImports(b: *std.Build, args: anytype) []const std.Build.Module.Import {
    const nanoui_dep = b.dependency("nanoui", .{
        .target = args.target,
        .optimize = args.optimize,
    });
    return &.{
        .{ .name = "nanoui", .module = nanoui_dep.module("nanoui") },
    };
}
