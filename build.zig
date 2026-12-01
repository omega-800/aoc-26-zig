const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const days = discoverDays(b) catch @panic("failed to scan src");

    const runner = b.addExecutable(.{
        .name = "main",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    b.installArtifact(runner);

    const run_runner = b.addRunArtifact(runner);

    for (days) |day| {
        const source = b.fmt("src/{s}/main.zig", .{day});
        const exe = b.addExecutable(.{
            .name = b.fmt("day-{s}", .{day}),
            .root_module = b.createModule(.{
                .root_source_file = b.path(source),
                .target = target,
                .optimize = optimize,
            }),
        });

        b.installArtifact(exe);
        run_runner.addArtifactArg(exe);
    }

    const run_step = b.step("run", "Run all day programs sequentially");
    run_step.dependOn(&run_runner.step);
}

fn discoverDays(b: *std.Build) ![][]const u8 {
    const allocator = b.allocator;
    const io = b.graph.io;

    var src_dir = try std.Io.Dir.cwd().openDir(
        io,
        "src",
        .{ .iterate = true },
    );
    defer src_dir.close(io);

    var days: std.ArrayList([]const u8) = .empty;
    var it = src_dir.iterate();

    while (try it.next(io)) |entry| {
        if (entry.kind != .directory) continue;

        const source = b.fmt("{s}/main.zig", .{entry.name});
        src_dir.access(io, source, .{}) catch continue;

        try days.append(allocator, try allocator.dupe(u8, entry.name));
    }

    std.mem.sort([]const u8, days.items, {}, lessThan);
    return days.toOwnedSlice(allocator);
}

fn lessThan(_: void, a: []const u8, b: []const u8) bool {
    return std.mem.lessThan(u8, a, b);
}
