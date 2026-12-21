namespace ffi_callback_core;

import std;

inline fn find_slot(active: const i64[:], cap: i64) -> i64 {
    for i in 0..cap {
        if active[(i) & 7] == 0 { return i; }
    }
    return -1;
}
