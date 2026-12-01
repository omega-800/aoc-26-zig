const std = @import("std");

pub fn main() void {
    std.debug.print("Day 08\n", .{});
    const input = @embedFile("input.txt");
    std.debug.print("{s}\n", .{input});
}
