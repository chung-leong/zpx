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

pub fn getIncludePaths(b: *std.Build, args: anytype) []const std.Build.LazyPath {
    if (args.target.result.os.tag == .macos) {
        if (b.lazyDependency("macos_sdk", .{})) |sdk| {
            args.library.root_module.addSystemFrameworkPath(sdk.path("Frameworks"));
            args.library.root_module.addSystemIncludePath(sdk.path("include"));
            args.library.root_module.addLibraryPath(sdk.path("lib"));
        }
    }
    return &.{};
}
