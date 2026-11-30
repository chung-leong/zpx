const std = @import("std");

const nanoui = @import("nanoui");
const ui = nanoui.ui;
const kit = nanoui.kit;

const Mode = enum {
    fast,
    balanced,
    thorough,

    pub fn label(self: Mode) []const u8 {
        return switch (self) {
            .fast => "Fast",
            .balanced => "Balanced",
            .thorough => "Thorough",
        };
    }
};

const ExitAction = enum {
    closed, // User clicked the window titlebar 'X'
    ok,
    cancel,
};

const FormState = struct {
    window: ?*nanoui.Window = null,

    // 1. Checklist items & checked flags
    items: []const []const u8,
    checked: []bool,

    // 2. Text field state (uses ui.TextBuffer)
    name_field: ui.TextBuffer = .{},

    // 3. Enum selection for the radio control
    selected_mode: Mode = .balanced,

    // 4. Tracks which button triggered the exit
    exit_action: ExitAction = .closed,

    fn init(allocator: std.mem.Allocator, items: []const []const u8) !FormState {
        const checked = try allocator.alloc(bool, items.len);
        @memset(checked, false);

        return .{
            .items = items,
            .checked = checked,
        };
    }

    fn deinit(self: *FormState, allocator: std.mem.Allocator) void {
        allocator.free(self.checked);
    }

    fn finish(self: *FormState, action: ExitAction) void {
        self.exit_action = action;
        if (self.window) |w| {
            self.window = null;
            w.close();
        }
    }

    fn view(s: *FormState, c: *ui.Context) void {
        const root = ui.div(c).column().sizeFull().p(20).gap(16);
        defer root.end();

        // --- 1. Text Field ---
        {
            const section = ui.div(c).column().gap(6);
            defer section.end();

            ui.text(c, "Project Name", .{ .weight = .semibold });
            _ = ui.textField(c, &s.name_field, .{
                .placeholder = "Enter name...",
                .width = .{ .px = 320 },
            });
        }

        // --- 2. Checklist from [][]const u8 ---
        {
            const section = ui.div(c).column().gap(6);
            defer section.end();

            ui.text(c, "Features", .{ .weight = .semibold });
            for (s.items, 0..) |item, i| {
                ui.key(c, item);
                _ = ui.checkbox(c, item, &s.checked[i]);
            }
        }

        // --- 3. Radio Control for Enum ---
        {
            const section = ui.div(c).column().gap(6);
            defer section.end();

            ui.text(c, "Mode", .{ .weight = .semibold });
            inline for (std.enums.values(Mode)) |value| {
                const selected = (s.selected_mode == value);

                ui.key(c, @tagName(value));
                if (ui.button(c, value.label(), .{
                    .variant = if (selected) .primary else .secondary,
                }).clicked) {
                    s.selected_mode = value;
                }
            }
        }

        // --- 4. OK & Cancel Buttons ---
        {
            const actions = ui.div(c).row().gap(10);
            defer actions.end();

            if (ui.button(c, "OK", .{ .variant = .primary }).clicked) {
                s.finish(.ok);
            }
            if (ui.button(c, "Cancel", .{}).clicked) {
                s.finish(.cancel);
            }
        }
    }
};

pub fn main(init: std.process.Init) !void {
    const app = try nanoui.App.create(init, .{
        .name = "Form Example",
        .quit_on_last_window_closed = true,
    });
    defer app.destroy();

    const options: []const []const u8 = &.{
        "Enable logging",
        "Auto-save on exit",
        "Use hardware acceleration",
    };

    var state = try FormState.init(init.gpa, options);
    defer state.deinit(init.gpa);

    const win = try app.newWindow(.{
        .title = "Configuration",
        .width = 400,
        .height = 440,
        .content = .{
            .view = .init(&state, FormState.view),
        },
    });
    state.window = win;

    try app.run();

    // Inspect results after app.run() returns
    std.debug.print("Exited via: {s}\n", .{@tagName(state.exit_action)});
    if (state.exit_action == .ok) {
        std.debug.print("Text: {s}\n", .{state.name_field.text()});
        std.debug.print("Mode: {s}\n", .{state.selected_mode.label()});
        for (state.items, state.checked) |item, is_checked| {
            std.debug.print("  [{c}] {s}\n", .{ @as(u8, if (is_checked) 'x' else ' '), item });
        }
    }
}
