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
    print("E2E OK");
}
