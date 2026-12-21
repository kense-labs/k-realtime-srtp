namespace realtime_srtp;
import std;
import .internal.realtime_srtp_core;

struct SrtpContext {
    key:         u64 = 0x55aa112233445566,
    highest_idx: i64 = -1,
    replay_mask: u64 = 0,
    accepted:    i64 = 0,
}

struct UnprotectResult {
    ok:          bool = false,
    rc:          i64  = 0,
    pkt_index:   i64  = 0,
    highest_idx: i64  = -1,
}

inline fn new_context(key: u64) -> SrtpContext {
    return SrtpContext { key: key, highest_idx: -1, replay_mask: 0, accepted: 0 };
}

inline fn srtp_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_packet_index"; }
    if rc == 2 { return "srtp_auth_tag_failed"; }
    if rc == 3 { return "srtp_replay_or_old_packet_rejected"; }
    return "unknown_srtp_error";
}

inline fn compute_tag(key: u64, pkt_index: i64, payload: const u8[:]) -> u64 {
    return realtime_srtp_core::srtp_mac(key, pkt_index, payload);
}

inline fn unprotect_packet(
    st:        SrtpContext&,
    pkt_index: i64,
    payload:   const u8[:],
    auth_tag:  u64,
) -> UnprotectResult {
    if pkt_index < 0 {
        return UnprotectResult { ok: false, rc: 1, highest_idx: st.highest_idx, .. };
    }
    if realtime_srtp_core::srtp_mac(st.key, pkt_index, payload) != auth_tag {
        return UnprotectResult { ok: false, rc: 2, highest_idx: st.highest_idx, .. };
    }
    if st.highest_idx < 0 {
        st.highest_idx = pkt_index;
        st.replay_mask = 1;
        st.accepted += 1;
        return UnprotectResult { ok: true, rc: 0, pkt_index: pkt_index, highest_idx: st.highest_idx };
    }
    if pkt_index > st.highest_idx {
        let delta = pkt_index - st.highest_idx;
        if delta >= 64 {
            st.replay_mask = 1;
        } else {
            st.replay_mask = (st.replay_mask << (delta as u64)) | 1;
        }
        st.highest_idx = pkt_index;
        st.accepted += 1;
        return UnprotectResult { ok: true, rc: 0, pkt_index: pkt_index, highest_idx: st.highest_idx };
    }
    let diff = st.highest_idx - pkt_index;
    if diff >= 64 {
        return UnprotectResult { ok: false, rc: 3, highest_idx: st.highest_idx, .. };
    }
    let bit: u64 = 1 << (diff as u64);
    if (st.replay_mask & bit) != 0 {
        return UnprotectResult { ok: false, rc: 3, highest_idx: st.highest_idx, .. };
    }
    st.replay_mask |= bit;
    st.accepted += 1;
    return UnprotectResult { ok: true, rc: 0, pkt_index: pkt_index, highest_idx: st.highest_idx };
}
