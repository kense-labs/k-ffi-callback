import std;
import ffi_callback from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for fn_id in 0..2 {
        for tok in 0..2 {
            for close_it in 0..2 {
                for call_tok in 1..3 {
                    var c = ffi_callback::CallbackTable { cap: 2, .. };
                    let reg = ffi_callback::register_callback(c, fn_id, tok);
                    if reg.ok && close_it == 1 {
                        ffi_callback::close_scope(c, tok);
                    }
                    let exp = fn_id > 0 && tok > 0 && close_it == 0 && call_tok == tok;
                    let irc = if reg.ok { ffi_callback::invoke_callback(c, reg.slot, call_tok) } else { 1 };
                    let ok = irc == 0;
                    let post = if exp { c.invocations == 1 } else { c.invocations == 0 };
                    law(idx, exp, ok, post);
                    idx += 1;
                }
            }
        }
    }
}
