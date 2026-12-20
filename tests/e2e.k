import std;
import ffi_callback from "..";

fn main() {
    var c = ffi_callback::CallbackTable { cap: 2, .. };
    let h = ffi_callback::register_callback(c, 101, 7);
    assert(h.ok && ffi_callback::invoke_callback(c, h.slot, 7) == 0 && c.invocations == 1);

    ffi_callback::close_scope(c, 7);
    assert(ffi_callback::invoke_callback(c, h.slot, 7) == 3);
    assert(ffi_callback::callback_diagnostic(3) == "callback scope exited or stale token");

    let bad = ffi_callback::register_callback(c, 0, 7);
    assert(!bad.ok && bad.rc == 1);
    let h2 = ffi_callback::register_callback(c, 102, 8);
    assert(h2.ok);
    let full = ffi_callback::register_callback(c, 103, 9);
    assert(!full.ok && full.rc == 2);
    print("E2E OK");
}
