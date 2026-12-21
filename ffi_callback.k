namespace ffi_callback;

import std;
import .internal.ffi_callback_core;

struct CallbackTable {
    cap:         i64    = 4,
    active:      i64[8] = [0; 8],
    scope_open:  i64[8] = [0; 8],
    tokens:      i64[8] = [0; 8],
    invocations: i64    = 0,
}

struct CallbackHandle {
    ok:    bool = false,
    rc:    i64  = 0,
    slot:  i64  = -1,
    token: i64  = 0,
}

fn callback_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid callback handler id or scope token"; }
    if rc == 2 { return "callback table full"; }
    return "callback scope exited or stale token";
}

fn register_callback(c: CallbackTable&, fn_id: i64, scope_token: i64) -> CallbackHandle {
    if fn_id <= 0 || scope_token <= 0 {
        return CallbackHandle { ok: false, rc: 1, .. };
    }
    let s = ffi_callback_core::find_slot(c.active[..], c.cap);
    if s < 0 {
        return CallbackHandle { ok: false, rc: 2, .. };
    }
    c.active[(s) & 7] = fn_id;
    c.scope_open[(s) & 7] = 1;
    c.tokens[(s) & 7] = scope_token;
    return CallbackHandle { ok: true, rc: 0, slot: s, token: scope_token };
}

fn close_scope(c: CallbackTable&, scope_token: i64) {
    for i in 0..c.cap {
        if c.tokens[(i) & 7] == scope_token {
            c.scope_open[(i) & 7] = 0;
        }
    }
}

fn invoke_callback(c: CallbackTable&, slot: i64, token: i64) -> i64 {
    if slot < 0 || slot >= c.cap { return 3; }
    if c.active[slot] == 0 || c.scope_open[slot] == 0 || c.tokens[slot] != token {
        return 3;
    }
    c.invocations += 1;
    return 0;
}
