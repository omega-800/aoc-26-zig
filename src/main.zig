const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var args = init.minimal.args.iterate();
    _ = args.skip();

    while (args.next()) |exe_path| {
        var child = try std.process.spawn(init.io, .{
            .argv = &.{exe_path},
        });

        const term = try child.wait(init.io);
        switch (term) {
            .exited => |code| {
                if (code != 0) return error.DayProgramFailed;
            },
            else => return error.DayProgramFailed,
        }
    }
}

