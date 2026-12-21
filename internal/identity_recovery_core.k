namespace identity_recovery_core;
import std;

inline fn _k_idx(i: i64, n: i64) -> i64 {
    return if i < 0 { 0 } else if i >= n { n - 1 } else { i };
}
inline fn valid_code_fmt(c: const u8[:]) -> bool {
    if c.len < 8 || c.len > 32 { return false; }
    for i in c.len {
        let b = c[i];
        let ok = (b >= 65 && b <= 90) || (b >= 97 && b <= 122) || (b >= 48 && b <= 57) || b == 45;
        if !ok { return false; }
    }
    return true;
}

inline fn hash_code(c: const u8[:]) -> u64 {
    var h: u64 = 1469598103934665603;
    for i in c.len {
        var b = c[i];
        if b >= 97 && b <= 122 { b -= 32; }
        h = (h ^ (b as u64)) * 1099511628211;
    }
    return h;
}
