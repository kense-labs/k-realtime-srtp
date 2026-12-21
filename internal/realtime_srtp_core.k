namespace realtime_srtp_core;
import std;

inline fn srtp_mac(key: u64, pkt_index: i64, payload: const u8[:]) -> u64 {
    var h: u64 = (1469598103934665603 ^ key) * 1099511628211;
    h = (h ^ (pkt_index as u64)) * 1099511628211;
    for i in payload.len { h = (h ^ (payload[i] as u64)) * 1099511628211; }
    return h;
}
