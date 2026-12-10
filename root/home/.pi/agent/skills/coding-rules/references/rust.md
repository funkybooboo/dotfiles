# Rust -- the reference implementation

Everything is compiler-enforced, so the discipline is knowing *when* to spend
the ceremony.

```rust
// Rule 3 -- newtypes cost nothing and stop cross-assignment
struct UserId(u64);
struct OrderId(u64);
fn ship(o: OrderId) {}

// Rules 4, 15, 17 -- the state machine is the type; illegal transitions don't compile
enum Conn { Handshaking(TcpStream), Ready(TcpStream), Closed }
fn write(c: &mut Conn) -> Result<(), Error> {
    match c {
        Conn::Ready(s) => Ok(s.write_all(b"x")?),
        Conn::Handshaking(_) => Err(Error::NotReady),
        Conn::Closed => Err(Error::Closed),
    }
}

// Rule 21 -- the unsafe block is 3 lines and documents its own invariant
/// # Safety
/// `ptr` must be valid for `len` reads and stay alive for `'a`.
unsafe fn as_slice<'a>(ptr: *const u8, len: usize) -> &'a [u8] {
    std::slice::from_raw_parts(ptr, len)
}
```

Rules 6, 10, 16 are the ones people fight the compiler over -- that friction
*is* the design review. Rule 11 done right means `#[must_use]` on everything
that returns a `Result`, and `?` at every seam.
