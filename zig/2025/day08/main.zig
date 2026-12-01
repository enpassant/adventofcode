const std = @import("std");

const Position = struct {
    x: i64,
    y: i64,
    z: i64,
    circuit: ?usize,
};

const Connection = struct {
    item1: usize,
    item2: usize,
    distance: f64,
};

fn step1(steps: usize, data: []const u8, allocator: std.mem.Allocator) !u64 {
    var total: u64 = 1;

    var list: std.ArrayList(Position) = std.ArrayList(Position).empty;
    defer list.deinit(allocator);

    var it = std.mem.tokenizeAny(u8, data, " ,\r\n");
    while (it.next()) |x_str| {
        // std.debug.print("X: [{s}]\n", .{x_str});
        var pos: *Position = try list.addOne(allocator);
        pos.x = try std.fmt.parseInt(i64, x_str, 10);
        const y_str = it.next();
        pos.y = try std.fmt.parseInt(i64, y_str.?, 10);
        const z_str = it.next();
        pos.z = try std.fmt.parseInt(i64, z_str.?, 10);
        pos.circuit = null;
    }

    var close_connections: [1000]Connection = undefined;
    var close_connection_counts: usize = 0;
    const items = list.items;
    for (0..items.len) |i| {
        for (i + 1..items.len) |j| {
            const width = @abs(items[i].x - items[j].x) + 1;
            const height = @abs(items[i].y - items[j].y) + 1;
            const depth = @abs(items[i].z - items[j].z) + 1;
            const dist2: f64 = @floatFromInt(width * width + height * height + depth * depth);
            const dist = @sqrt(dist2);
            if (close_connection_counts == 0) {
                close_connections[0].item1 = i;
                close_connections[0].item2 = j;
                close_connections[0].distance = dist;
                close_connection_counts += 1;
            } else if (dist < close_connections[close_connection_counts - 1].distance) {
                var index: usize = close_connection_counts - 1;
                if (close_connection_counts < steps) {
                    close_connections[close_connection_counts].item1 = close_connections[close_connection_counts - 1].item1;
                    close_connections[close_connection_counts].item2 = close_connections[close_connection_counts - 1].item2;
                    close_connections[close_connection_counts].distance = close_connections[close_connection_counts - 1].distance;
                    close_connection_counts += 1;
                }
                while (index > 0) : (index -= 1) {
                    const ii = index - 1;
                    if (dist < close_connections[ii].distance) {
                        close_connections[ii + 1].item1 = close_connections[ii].item1;
                        close_connections[ii + 1].item2 = close_connections[ii].item2;
                        close_connections[ii + 1].distance = close_connections[ii].distance;
                    } else {
                        close_connections[ii + 1].item1 = i;
                        close_connections[ii + 1].item2 = j;
                        close_connections[ii + 1].distance = dist;
                        break;
                    }
                }
                if (index == 0) {
                    close_connections[0].item1 = i;
                    close_connections[0].item2 = j;
                    close_connections[0].distance = dist;
                }
            } else if (close_connection_counts < steps) {
                close_connections[close_connection_counts].item1 = i;
                close_connections[close_connection_counts].item2 = j;
                close_connections[close_connection_counts].distance = dist;
                close_connection_counts += 1;
            }
        }
    }

    var circuit_counts: [1000]usize = undefined;
    var next_circuit: usize = 0;
    for (0..steps) |ii| {
        if (items[close_connections[ii].item1].circuit) |c1| {
            if (items[close_connections[ii].item2].circuit) |c2| {
                if (c1 != c2) {
                    for (0..items.len) |i| {
                        var item: *Position = &items[i];
                        if (item.circuit == c1) {
                            item.circuit = c2;
                            circuit_counts[c2] += 1;
                        }
                    }
                    circuit_counts[c1] = 0;
                }
            } else {
                var item: *Position = &items[close_connections[ii].item2];
                item.circuit = c1;
                circuit_counts[c1] += 1;
            }
        } else if (items[close_connections[ii].item2].circuit) |c| {
            var item: *Position = &items[close_connections[ii].item1];
            item.circuit = c;
            circuit_counts[c] += 1;
        } else {
            var item: *Position = &items[close_connections[ii].item1];
            item.circuit = next_circuit;
            item = &items[close_connections[ii].item2];
            item.circuit = next_circuit;
            circuit_counts[next_circuit] = 2;
            next_circuit += 1;
        }
        // std.debug.print("Cir: [{any}]\n", .{circuit_counts[0..next_circuit]});
    }

    // std.debug.print("Con: [{any}]\n", .{close_connections[0..close_connection_counts]});

    std.mem.sort(usize, circuit_counts[0..next_circuit], {}, comptime std.sort.desc(usize));

    // std.debug.print("Cir: [{any}]\n", .{circuit_counts[0..next_circuit]});

    for (0..3) |i| {
        if (circuit_counts[i] > 0) {
            total *= circuit_counts[i];
        }
    }

    return total;
}

fn step2(data: []const u8, allocator: std.mem.Allocator) !u64 {
    var total: u64 = 1;

    var list: std.ArrayList(Position) = std.ArrayList(Position).empty;
    defer list.deinit(allocator);

    var it = std.mem.tokenizeAny(u8, data, " ,\r\n");
    while (it.next()) |x_str| {
        // std.debug.print("X: [{s}]\n", .{x_str});
        var pos: *Position = try list.addOne(allocator);
        pos.x = try std.fmt.parseInt(i64, x_str, 10);
        const y_str = it.next();
        pos.y = try std.fmt.parseInt(i64, y_str.?, 10);
        const z_str = it.next();
        pos.z = try std.fmt.parseInt(i64, z_str.?, 10);
        pos.circuit = null;
    }
    const steps = @min(5000, list.capacity * (list.capacity - 1));

    var close_connections: [10000]Connection = undefined;
    var close_connection_counts: usize = 0;
    const items = list.items;
    for (0..items.len) |i| {
        for (i + 1..items.len) |j| {
            const width = @abs(items[i].x - items[j].x) + 1;
            const height = @abs(items[i].y - items[j].y) + 1;
            const depth = @abs(items[i].z - items[j].z) + 1;
            const dist2: f64 = @floatFromInt(width * width + height * height + depth * depth);
            const dist = @sqrt(dist2);
            if (close_connection_counts == 0) {
                close_connections[0].item1 = i;
                close_connections[0].item2 = j;
                close_connections[0].distance = dist;
                close_connection_counts += 1;
            } else if (dist < close_connections[close_connection_counts - 1].distance) {
                var index: usize = close_connection_counts - 1;
                if (close_connection_counts < steps) {
                    close_connections[close_connection_counts].item1 = close_connections[close_connection_counts - 1].item1;
                    close_connections[close_connection_counts].item2 = close_connections[close_connection_counts - 1].item2;
                    close_connections[close_connection_counts].distance = close_connections[close_connection_counts - 1].distance;
                    close_connection_counts += 1;
                }
                while (index > 0) : (index -= 1) {
                    const ii = index - 1;
                    if (dist < close_connections[ii].distance) {
                        close_connections[ii + 1].item1 = close_connections[ii].item1;
                        close_connections[ii + 1].item2 = close_connections[ii].item2;
                        close_connections[ii + 1].distance = close_connections[ii].distance;
                    } else {
                        close_connections[ii + 1].item1 = i;
                        close_connections[ii + 1].item2 = j;
                        close_connections[ii + 1].distance = dist;
                        break;
                    }
                }
                if (index == 0) {
                    close_connections[0].item1 = i;
                    close_connections[0].item2 = j;
                    close_connections[0].distance = dist;
                }
            } else if (close_connection_counts < steps) {
                close_connections[close_connection_counts].item1 = i;
                close_connections[close_connection_counts].item2 = j;
                close_connections[close_connection_counts].distance = dist;
                close_connection_counts += 1;
            }
        }
    }

    var circuit_counts: [10000]usize = undefined;
    var next_circuit: usize = 0;
    var last_circuit: usize = 0;
    for (0..close_connection_counts) |ii| {
        if (items[close_connections[ii].item1].circuit) |c1| {
            if (items[close_connections[ii].item2].circuit) |c2| {
                if (c1 != c2) {
                    for (0..items.len) |i| {
                        var item: *Position = &items[i];
                        if (item.circuit == c1) {
                            item.circuit = c2;
                            circuit_counts[c2] += 1;
                        }
                    }
                    circuit_counts[c1] = 0;
                    last_circuit = c2;
                }
            } else {
                var item: *Position = &items[close_connections[ii].item2];
                item.circuit = c1;
                circuit_counts[c1] += 1;
                last_circuit = c1;
            }
        } else if (items[close_connections[ii].item2].circuit) |c| {
            var item: *Position = &items[close_connections[ii].item1];
            item.circuit = c;
            circuit_counts[c] += 1;
            last_circuit = c;
        } else {
            var item: *Position = &items[close_connections[ii].item1];
            item.circuit = next_circuit;
            item = &items[close_connections[ii].item2];
            item.circuit = next_circuit;
            circuit_counts[next_circuit] = 2;
            next_circuit += 1;
        }
        if (circuit_counts[last_circuit] >= list.items.len) {
            const item1 = items[close_connections[ii].item1];
            const item2 = items[close_connections[ii].item2];
            total = std.math.cast(u64, item1.x * item2.x).?;
            break;
        }
        // std.debug.print("Cir: [{any}]\n", .{circuit_counts[0..next_circuit]});
    }

    return total;
}

test "Day 02 test Part 1 result is good" {
    const data = @embedFile("test.txt");
    try std.testing.expectEqual(40, step1(10, data, std.testing.allocator));
}

test "Day 02 test Part 2 result is good" {
    const data = @embedFile("test.txt");
    try std.testing.expectEqual(25272, step2(data, std.testing.allocator));
}

test "Day 02 input Part 1 result is good" {
    const data = @embedFile("input.txt");
    try std.testing.expectEqual(330786, step1(1000, data, std.testing.allocator));
}

test "Day 02 input Part 2 result is good" {
    const data = @embedFile("input.txt");
    try std.testing.expectEqual(9876636978528, step2(data, std.testing.allocator));
}
