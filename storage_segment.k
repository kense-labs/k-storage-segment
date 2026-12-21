namespace storage_segment;

import std;
import .internal.storage_segment_core;

struct BlobSlice {
    ok:          bool = false,
    rc:          i64  = 0,
    payload_len: i64  = 0,
    next_off:    i64  = 0,
}

inline fn segment_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "offset out of segment bounds"; }
    if rc == 2 { return "invalid segment record magic"; }
    return "corrupted segment payload checksum";
}

inline fn append_blob(seg: u8[>..]&, data: const u8[:]) -> bool {
    if data.len <= 0 || data.len > 200 { return false; }
    seg.push(0x5E);
    seg.push(data.len as! u8);
    let start = seg.len;
    for i in 0..data.len { seg.push(data[i]); }
    let c = storage_segment_core::payload_sum(seg[..], start, seg.len);
    seg.push(c);
    return true;
}

inline fn read_blob(buf: const u8[:], off: i64) -> BlobSlice {
    if off < 0 || off + 3 > buf.len {
        return BlobSlice { ok: false, rc: 1, payload_len: 0, next_off: 0 };
    }
    if buf[off] != 0x5E {
        return BlobSlice { ok: false, rc: 2, payload_len: 0, next_off: 0 };
    }
    let plen = buf[off + 1] as! i64;
    let end = off + 2 + plen;
    if plen <= 0 || end + 1 > buf.len {
        return BlobSlice { ok: false, rc: 1, payload_len: 0, next_off: 0 };
    }
    let want = storage_segment_core::payload_sum(buf, off + 2, end);
    if buf[end] != want {
        return BlobSlice { ok: false, rc: 3, payload_len: 0, next_off: 0 };
    }
    return BlobSlice { ok: true, rc: 0, payload_len: plen, next_off: end + 1 };
}
