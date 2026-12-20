import std;
import identity_recovery from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let tries = ["CODE-0001", "CODE-0002", "CODE-9999", "short"];
    for pre_burn in 2 {
        for ti in 4 {
            var st = identity_recovery::new_set();
            assert(identity_recovery::add_code(st, "CODE-0001"));
            assert(identity_recovery::add_code(st, "CODE-0002"));
            if pre_burn == 1 { assert(identity_recovery::consume_code(st, "CODE-0001").ok); }
            let before = st.remaining;
            let r = identity_recovery::consume_code(st, tries[ti]);
            let exp = (ti == 0 && pre_burn == 0) || (ti == 1);
            let post = if exp {
                r.rc == 0 && st.remaining == before - 1
            } else {
                r.rc != 0 && st.remaining == before
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
