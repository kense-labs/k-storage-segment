import std;
import storage_segment from "..";

fn main() {
    var seg: u8[>..] = [];
    assert(storage_segment::append_blob(seg, "hello"));
    assert(storage_segment::append_blob(seg, "kv"));
    let r1 = storage_segment::read_blob(seg[..], 0);
    assert(r1.ok && r1.payload_len == 5 && r1.next_off == 8);
    let r2 = storage_segment::read_blob(seg[..], r1.next_off);
    assert(r2.ok && r2.payload_len == 2);

    seg[3] = seg[3] ^ 1;
    let bad = storage_segment::read_blob(seg[..], 0);
    assert(!bad.ok && bad.rc == 3);
    assert(storage_segment::segment_diagnostic(bad.rc) == "corrupted segment payload checksum");
    // edge coverage
    let e_off = storage_segment::read_blob(seg[..], -1);
    assert(!e_off.ok && e_off.rc == 1 && storage_segment::segment_diagnostic(e_off.rc) == "offset out of segment bounds");
    let bad_m: u8[4] = [0x00, 1, 65, 65];
    let e_m = storage_segment::read_blob(bad_m[..], 0);
    assert(!e_m.ok && e_m.rc == 2 && storage_segment::segment_diagnostic(e_m.rc) == "invalid segment record magic");
    let trunc_s: u8[3] = [0x5E, 5, 65];
    let e_tr = storage_segment::read_blob(trunc_s[..], 0);
    assert(!e_tr.ok && e_tr.rc == 1);
    print("E2E OK");
}
