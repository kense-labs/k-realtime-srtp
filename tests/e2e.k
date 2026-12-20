import std;
import realtime_srtp from "..";

fn main() {
    // 01: accept packet 100, out-of-order 98, reject replay 98
    var ctx = realtime_srtp::new_context(0x1234);
    let t100 = realtime_srtp::compute_tag(0x1234, 100, "vid");
    let t98 = realtime_srtp::compute_tag(0x1234, 98, "vid");
    assert(realtime_srtp::unprotect_packet(ctx, 100, "vid", t100).ok);
    assert(realtime_srtp::unprotect_packet(ctx, 98, "vid", t98).ok);

    // 02: diagnostics for replay, too-old packet, forged MAC
    let e1 = realtime_srtp::unprotect_packet(ctx, 98, "vid", t98);
    assert(!e1.ok && e1.rc == 3 && realtime_srtp::srtp_diagnostic(e1.rc) == "srtp_replay_or_old_packet_rejected");
    let t36 = realtime_srtp::compute_tag(0x1234, 36, "vid");
    let e2 = realtime_srtp::unprotect_packet(ctx, 36, "vid", t36);
    assert(!e2.ok && e2.rc == 3);
    let e3 = realtime_srtp::unprotect_packet(ctx, 101, "vid", 0);
    assert(!e3.ok && e3.rc == 2 && realtime_srtp::srtp_diagnostic(e3.rc) == "srtp_auth_tag_failed");

    // 03: valid packet 99 still accepted inside window
    let t99 = realtime_srtp::compute_tag(0x1234, 99, "vid");
    assert(realtime_srtp::unprotect_packet(ctx, 99, "vid", t99).ok && ctx.accepted == 3);
    print("E2E OK");
}
