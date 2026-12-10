# Zig

Rust's discipline without the borrow checker; the compiler is strict about
the parts that matter and trusts you with memory.

```zig
// Rules 1, 15 -- tagged union, switch is exhaustive by the compiler
const Conn = union(enum) { handshaking: std.net.Stream, ready: std.net.Stream, closed };
switch (c) {
    .ready => |s| try s.writeAll("x"),
    .handshaking => return error.NotReady,
    .closed => return error.Closed,
}

// Rule 11 -- error unions, and `try` is `?`
fn parse(s: []const u8) !u32 { ... }
const n = parse(s) catch |e| switch (e) { error.Overflow => 0, else => return e };

// Rule 8 -- defer and errdefer (cleanup only on the error path)
const buf = try alloc.alloc(u8, 1024);
defer alloc.free(buf);
errdefer conn.close();

// Rule 10 -- the allocator is a parameter; no hidden heap
fn build(alloc: std.mem.Allocator) ![]u8 { ... }
```

Rule 21: `@setRuntimeSafety(false)` and `unreachable` are the unsafe
boundary -- pair them with a comment stating the invariant. Rule 24: `zig
test` and `-Doptimize=Debug` with safety checks on in CI.
