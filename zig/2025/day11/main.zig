const std = @import("std");

const Device = struct {
    count: u64 = 0,
    dac: u64 = 0,
    fft: u64 = 0,
    dac_fft: u64 = 0,
};

fn step1(data: []const u8, allocator: std.mem.Allocator) !u64 {
    var total: u64 = 0;

    var graph = Graph(Device, void).init(allocator);
    defer graph.deinit();

    var it = std.mem.tokenizeAny(u8, data, "\r\n");
    while (it.next()) |line| {
        var it_dev = std.mem.tokenizeAny(u8, line, " :");
        if (it_dev.next()) |name| {
            try graph.addNode(name, Device{});
            while (it_dev.next()) |child| {
                try graph.addChild(name, child);
            }
            // std.debug.print(
            //     "{s} -> Device: {s}, {}, {}\n",
            //     .{ name, device.name, device.connect_count, device.count },
            // );
        }
    }
    const out = Device{};
    try graph.addNode("out", out);
    var you = try graph.getNodePtr("you");
    you.count = 1;

    if (try graph.bfs(u64, "you", {}, goal, step)) |result| {
        total = result;
    }

    return total;
}

fn step2(
    data: []const u8,
    allocator: std.mem.Allocator,
    start: []const u8,
    end: []const u8,
) !u64 {
    var total: u64 = 0;

    var graph = Graph(Device, []const u8).initContext(allocator, end);
    defer graph.deinit();

    var it = std.mem.tokenizeAny(u8, data, "\r\n");
    while (it.next()) |line| {
        var it_dev = std.mem.tokenizeAny(u8, line, " :");
        if (it_dev.next()) |name| {
            try graph.addNode(
                name,
                Device{},
            );
            while (it_dev.next()) |child| {
                try graph.addChild(name, child);
            }
            // std.debug.print(
            //     "{s} -> Device: {s}, {}, {}\n",
            //     .{ name, device.name, device.connect_count, device.count },
            // );
        }
    }
    const out = Device{};
    try graph.addNode("out", out);
    var you = try graph.getNodePtr(start);
    you.count = 1;

    _ = try graph.bfs(u64, start, end, goal_2, step_2);
    const res = try graph.getNodePtr(end);
    total = res.count;
    std.debug.print("Res: {} \n", .{total});

    // if (try graph.bfs(u64, "svr", {}, goal_2, step_2)) |result| {
    //     const dac = try graph.getNodePtr("dac");
    //     const fft = try graph.getNodePtr("fft");
    //     const res = try graph.getNodePtr("out");
    //     total = dac.dac * fft.fft * result;
    //     std.debug.print(
    //         "Check goal: {}, {}, {}\n",
    //         .{ dac, fft, res },
    //     );
    //     if (dac.dac_fft > 0) {
    //         // svr -> fft -> dac -> out
    //         // const dac_out = res.dac_fft / dac.dac_fft;
    //         total = fft.fft * dac.dac_fft / res.dac_fft * res.fft;
    //     } else {
    //         // svr -> dac -> fft  -> out
    //         // const fft_out = res.dac_fft / fft.dac_fft;
    //         total = dac.dac * fft.dac_fft / res.dac_fft * res.dac;
    //     }
    //     // total = result;
    //     // if (dac)
    // }

    return total;
}

fn goal(_: void, key: []const u8, node: Device) ?u64 {
    // std.debug.print(
    //     "Check goal: {s}, {}\n",
    //     .{ key, node.count },
    // );
    if (std.mem.eql(u8, key, "out")) {
        return node.count;
    } else {
        return null;
    }
}

fn goal_2(end: []const u8, key: []const u8, _: Device) ?u64 {
    if (std.mem.eql(u8, key, end)) {
        // return node.count;
        return null;
    } else {
        return null;
    }
}

fn step(
    _: void,
    _: []const u8,
    _: []const u8,
    from: *Device,
    to: *Device,
) void {
    // std.debug.print(
    //     "Step: {}, {}\n",
    //     .{ from.count, to.count },
    // );
    to.count += from.count;
}

fn step__(
    _: void,
    _: []const u8,
    _: []const u8,
    from: *Device,
    to: *Device,
) void {
    // std.debug.print(
    //     "Step: {}, {}\n",
    //     .{ from.count, to.count },
    // );
    to.count += from.count;
}

fn step_2(
    _: []const u8,
    _: []const u8,
    toKey: []const u8,
    from: *Device,
    to: *Device,
) void {
    to.count += from.count;
    var dac_fft = from.dac_fft;
    if (std.mem.eql(u8, toKey, "dac")) {
        if (from.fft > 0) {
            dac_fft = from.fft;
        } else {
            to.dac += from.count;
        }
    } else {
        to.dac += from.dac;
    }
    if (std.mem.eql(u8, toKey, "fft")) {
        if (from.dac > 0) {
            dac_fft = from.dac;
        } else {
            to.fft += from.count;
        }
    } else {
        to.fft += from.fft;
    }
    to.dac_fft += dac_fft;
    // std.debug.print(
    //     "Step before: {s} -> {s} {}\n",
    //     .{ fromKey, toKey, to },
    // );
}

fn step_2_orig(
    _: void,
    _: []const u8,
    toKey: []const u8,
    from: *Device,
    to: *Device,
) void {
    to.count += from.count;
    to.dac += from.dac;
    to.fft += from.fft;
    to.dac_fft += from.dac_fft;
    if (std.mem.eql(u8, toKey, "dac")) {
        to.dac += from.count;
        to.dac_fft += from.fft;
    }
    if (std.mem.eql(u8, toKey, "fft")) {
        to.fft += from.count;
        to.dac_fft += from.dac;
    }
    // std.debug.print(
    //     "Step before: {s} -> {}\n",
    //     .{ toKey, to },
    // );
}

fn Graph(
    comptime N: type,
    comptime Context: type,
) type {
    return struct {
        allocator: std.mem.Allocator,
        ctx: Context,
        nodes: std.StringHashMap(Node()),

        const Self = @This();

        pub fn init(allocator: std.mem.Allocator) Self {
            if (@sizeOf(Context) != 0) {
                @compileError("Context must be specified! Call initContext(allocator, ctx) instead.");
            }
            return .{
                .allocator = allocator,
                .ctx = undefined,
                .nodes = std.StringHashMap(Node()).init(allocator),
            };
        }

        pub fn initContext(allocator: std.mem.Allocator, ctx: Context) Self {
            return .{
                .allocator = allocator,
                .ctx = ctx,
                .nodes = std.StringHashMap(Node()).init(allocator),
            };
        }

        pub fn deinit(self: *Self) void {
            var it = self.nodes.iterator();
            while (it.next()) |node| {
                node.value_ptr.childs.deinit(self.allocator);
            }
            defer self.nodes.deinit();
        }

        pub fn Node() type {
            return struct {
                value: N,
                childs: std.ArrayList([]const u8),

                const NodeSelf = @This();

                pub fn of(self: *NodeSelf, value: N) void {
                    self.value = value;
                    self.childs = std.ArrayList([]const u8).empty;
                }
            };
        }

        pub fn addNode(self: *Self, key: []const u8, value: N) !void {
            const entry = try self.nodes.getOrPut(key);
            entry.value_ptr.of(value);
        }

        pub fn getNodePtr(self: *Self, key: []const u8) !*N {
            const entry = try self.nodes.getOrPut(key);
            return &entry.value_ptr.value;
        }

        pub fn addChild(self: *Self, key: []const u8, child: []const u8) !void {
            const entry = try self.nodes.getOrPut(key);
            var node = entry.value_ptr;
            try node.childs.append(self.allocator, child);
        }

        pub fn bfs(
            self: *Self,
            comptime Out: type,
            root: []const u8,
            context: Context,
            goal_fn: fn (Context, []const u8, N) ?Out,
            step_fn: fn (Context, []const u8, []const u8, *Device, *Device) void,
        ) !?Out {
            const NodeL = struct {
                data: []const u8,
                node: std.DoublyLinkedList.Node = .{},
            };
            var node_arr: [1000]NodeL = undefined;
            var nc: usize = 0;
            var queue: std.DoublyLinkedList = .{};

            var explored = std.StringHashMap(void).init(self.allocator);
            defer explored.deinit();

            var rootNode = NodeL{ .data = root };
            queue.append(&rootNode.node);
            try explored.put(root, {});

            var qs: usize = 1;

            while (queue.popFirst()) |v| {
                qs -= 1;
                // std.debug.print("Queue size: {}\n", .{qs});
                const nodel: *NodeL = @fieldParentPtr("node", v);
                const node = try self.getNodePtr(nodel.data);
                if (goal_fn(context, nodel.data, node.*)) |result| {
                    return result;
                }
                const nodes = self.nodes.get(nodel.data).?.childs;
                for (nodes.items) |w| {
                    // std.debug.print("Adjacent: {s}\n", .{w});
                    const to = try self.getNodePtr(w);
                    step_fn(context, nodel.data, w, node, to);
                    if (!explored.contains(w)) {
                        try explored.put(w, {});
                        node_arr[nc] = NodeL{ .data = w };
                        queue.append(&(node_arr[nc].node));
                        nc += 1;
                        qs += 1;
                    }
                }
                // std.debug.print("Queue size: {}\n", .{queue.len()});
            }

            return null;
        }
    };
}

test "Day 11 test Part 1 result is good" {
    const data = @embedFile("test.txt");
    try std.testing.expectEqual(5, step1(data, std.testing.allocator));
}

test "Day 11 test Part 2 result is good" {
    const data = @embedFile("test3.txt");

    const svr_dac = try step2(data, std.testing.allocator, "svr", "dac");
    const dac_fft = try step2(data, std.testing.allocator, "dac", "fft");
    const fft_out = try step2(data, std.testing.allocator, "fft", "out");
    const svr_fft = try step2(data, std.testing.allocator, "svr", "fft");
    const fft_dac = try step2(data, std.testing.allocator, "fft", "dac");
    const dac_out = try step2(data, std.testing.allocator, "dac", "out");
    const total = svr_dac * dac_fft * fft_out + svr_fft * fft_dac * dac_out;
    try std.testing.expectEqual(2, total);
}

test "Day 11 input Part 1 result is good" {
    const data = @embedFile("input.txt");
    try std.testing.expectEqual(668, step1(data, std.testing.allocator));
}

test "Day 11 input Part 2 result is good" {
    const data = @embedFile("input.txt");
    // Too Low: 1222161754320
    // Wrong: 3666485262960
    // try std.testing.expectEqual(7332970525920, step2(data, std.testing.allocator));
    const svr_dac = try step2(data, std.testing.allocator, "svr", "dac");
    const dac_fft = try step2(data, std.testing.allocator, "dac", "fft");
    const fft_out = try step2(data, std.testing.allocator, "fft", "out");
    const svr_fft = try step2(data, std.testing.allocator, "svr", "fft");
    const fft_dac = try step2(data, std.testing.allocator, "fft", "dac");
    const dac_out = try step2(data, std.testing.allocator, "dac", "out");
    const total = svr_dac * dac_fft * fft_out + svr_fft * fft_dac * dac_out;
    try std.testing.expectEqual(1222161754320, total);
}
