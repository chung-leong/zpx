const std = @import("std");

const nanoui = @import("nanoui");
const ui = nanoui.ui;

const AppState = struct {
    clicks: usize = 0,

    fn view(s: *AppState, c: *ui.Context) void {
        // Full-window centered column layout
        const col = ui.div(c).column().sizeFull().center().gap(16);
        defer col.end();

        ui.textf(c, .{ .size = 24, .weight = .bold }, "Clicked: {d}", .{s.clicks});

        if (ui.button(c, "Click Me", .{ .variant = .primary }).clicked) {
            s.clicks += 1;
        }
    }
};

pub fn main(init: std.process.Init) !void {
    const app = try nanoui.App.create(init, .{ .name = "Button Example" });
    defer app.destroy();

    var state: AppState = .{};

    // Pass `.view` instead of `.page` to render pure Zig widgets with zero WebView
    _ = try app.newWindow(.{
        .title = "NanoUI Button",
        .width = 400,
        .height = 300,
        .content = .{
            .view = .init(&state, AppState.view),
        },
    });

    try app.run();
}
