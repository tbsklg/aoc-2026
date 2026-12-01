const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const input = try std.Io.Dir.cwd().readFileAlloc(
        init.io,
        "input.txt",
        init.gpa,
        .unlimited,
    );
    defer init.gpa.free(input);

    var lines = std.mem.splitScalar(u8, input, '\n');

    var counts: std.array_hash_map.String(usize) = .empty;
    defer counts.deinit(init.gpa);

    while (lines.next()) |l| {
        if (l.len == 0) continue;

        const item = counts.getEntry(l);

        if (item) |i| {
            i.value_ptr.* += 1;
        } else {
            try counts.put(init.gpa, l, 1);
        }
    }

    const ValueSortContext = struct {
        values: []usize,

        pub fn lessThan(ctx: @This(), a_index: usize, b_index: usize) bool {
            return ctx.values[a_index] > ctx.values[b_index];
        }
    };

    counts.sort(ValueSortContext{ .values = counts.values() });

    const ks = counts.keys();
    var most_common: usize = 1;

    for (ks[0..3]) |k| {
        most_common *= try std.fmt.parseInt(usize, k, 10);
    }

    std.debug.print("part 1: {}\n", .{most_common});


    var least_common: usize = 1;
    for (ks[ks.len - 3..]) |k| {
        least_common *= try std.fmt.parseInt(usize, k, 10);
    }

    std.debug.print("part 2: {}", .{least_common});
}
