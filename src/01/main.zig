const std = @import("std");

pub fn main() !void {
    std.debug.print("Day 01\n", .{});
    const input = @embedFile("input.txt");
    std.debug.print("{s}\n", .{input});
    var lines = std.mem.splitScalar(u8, input, '\n');

    while (lines.next()) |rline| {
        const line = std.mem.trim(u8, rline, " \t\r");

        if (line.len == 0) continue;

        const value = try std.fmt.parseInt(i64, line, 10);
        std.debug.print("{d}\n", .{value});
    }
}
