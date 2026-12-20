import std;
import realtime_srtp from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let p_idxs = [36, 98, 99, 100, 101];
    for pi in 5 {
        for tag_ok in 2 {
            var ctx = realtime_srtp::new_context(0x99);
            // Set highest_idx=100 with bit0 (100) and bit2 (98) already seen
            ctx.highest_idx = 100;
            ctx.replay_mask = 5;
            let good_t = realtime_srtp::compute_tag(0x99, p_idxs[pi], "f");
            let t = if tag_ok == 1 { good_t } else { good_t ^ 1 };
            let r = realtime_srtp::unprotect_packet(ctx, p_idxs[pi], "f", t);
            let exp = tag_ok == 1 && (p_idxs[pi] == 99 || p_idxs[pi] == 101);
            let post = if exp {
                r.rc == 0 && ctx.accepted == 1
            } else {
                r.rc != 0 && ctx.accepted == 0
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
