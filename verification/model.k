import std;
import storage_segment from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for off in 0..3 {
        for bad_m in 0..2 {
            for bad_c in 0..2 {
                for trunc in 0..2 {
                    var seg: u8[>..] = [];
                    storage_segment::append_blob(seg, "abc");
                    if bad_m == 1 { seg[0] = 0x11; }
                    if bad_c == 1 { seg[5] = seg[5] ^ 1; }
                    let n = if trunc == 1 { 4 } else { seg.len };
                    let exp = off == 0 && bad_m == 0 && bad_c == 0 && trunc == 0;
                    let r = storage_segment::read_blob(seg[0..n], off);
                    let post = if exp { r.rc == 0 && r.payload_len == 3 && r.next_off == 6 } else { r.rc > 0 && r.payload_len == 0 };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
