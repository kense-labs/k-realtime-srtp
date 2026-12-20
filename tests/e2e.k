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
    // diagnostic coverage
    assert(realtime_srtp::srtp_diagnostic(0) == "ok");
    assert(realtime_srtp::srtp_diagnostic(1) == "invalid_packet_index");
    assert(realtime_srtp::srtp_diagnostic(2) == "srtp_auth_tag_failed");
    assert(realtime_srtp::srtp_diagnostic(3) == "srtp_replay_or_old_packet_rejected");
    assert(realtime_srtp::srtp_diagnostic(99) == "unknown_srtp_error");
    assert(realtime_srtp::srtp_diagnostic(-1) == "unknown_srtp_error");
    // edge coverage
    let e4 = realtime_srtp::unprotect_packet(ctx, -1, "vid", 0);
    assert(!e4.ok && e4.rc == 1);
    let t105 = realtime_srtp::compute_tag(0x1234, 105, "vid");
    let r_adv = realtime_srtp::unprotect_packet(ctx, 105, "vid", t105);
    assert(r_adv.ok && r_adv.highest_idx == 105);
    let t200 = realtime_srtp::compute_tag(0x1234, 200, "vid");
    let r_jump = realtime_srtp::unprotect_packet(ctx, 200, "vid", t200);
    assert(r_jump.ok && r_jump.highest_idx == 200);
    print("E2E OK");
}
