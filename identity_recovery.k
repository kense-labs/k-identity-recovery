namespace identity_recovery;
import std;
import .internal.identity_recovery_core;

struct RecoverySet {
    hashes:    u64[10]  = [0; 10],
    used:      bool[10] = [false; 10],
    total:     i64      = 0,
    remaining: i64      = 0,
}

struct ConsumeResult {
    ok:        bool = false,
    rc:        i64  = 0,
    remaining: i64  = 0,
}

fn new_set() -> RecoverySet {
    return RecoverySet { .. };
}

fn recovery_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_recovery_code_format"; }
    if rc == 2 { return "recovery_code_not_found"; }
    if rc == 3 { return "recovery_code_already_consumed"; }
    return "unknown_recovery_error";
}

fn add_code(st: RecoverySet&, code: const u8[:]) -> bool {
    if st.total >= 10 || !identity_recovery_core::valid_code_fmt(code) { return false; }
    let h = identity_recovery_core::hash_code(code);
    for i in st.total {
        if st.hashes[identity_recovery_core::_k_idx(i, 10)] == h { return false; }
    }
    st.hashes[identity_recovery_core::_k_idx(st.total, 10)] = h;
    st.used[identity_recovery_core::_k_idx(st.total, 10)] = false;
    st.total += 1;
    st.remaining += 1;
    return true;
}

fn consume_code(st: RecoverySet&, code: const u8[:]) -> ConsumeResult {
    if !identity_recovery_core::valid_code_fmt(code) {
        return ConsumeResult { ok: false, rc: 1, remaining: st.remaining };
    }
    let h = identity_recovery_core::hash_code(code);
    for i in st.total {
        if st.hashes[identity_recovery_core::_k_idx(i, 10)] == h {
            if st.used[i] {
                return ConsumeResult { ok: false, rc: 3, remaining: st.remaining };
            }
            st.used[identity_recovery_core::_k_idx(i, 10)] = true;
            st.remaining -= 1;
            return ConsumeResult { ok: true, rc: 0, remaining: st.remaining };
        }
    }
    return ConsumeResult { ok: false, rc: 2, remaining: st.remaining };
}
