namespace storage_segment_core;

import std;

inline fn payload_sum(buf: const u8[:], start: i64, end: i64) -> u8 {
    var s: i64 = 3;
    for i in start..end { s = (s * 17 + (buf[i] as! i64)) % 251; }
    return s as! u8;
}
