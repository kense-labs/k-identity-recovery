import std;
import identity_recovery from "..";

fn main() {
    // 01: register 2 codes, consume case-insensitively once
    var st = identity_recovery::new_set();
    assert(identity_recovery::add_code(st, "ABCD-1234"));
    assert(identity_recovery::add_code(st, "EFGH-5678"));
    let r1 = identity_recovery::consume_code(st, "abcd-1234");
    assert(r1.ok && r1.remaining == 1);

    // 02: diagnostics for replay, unknown, bad format
    let e1 = identity_recovery::consume_code(st, "ABCD-1234");
    assert(!e1.ok && e1.rc == 3 && identity_recovery::recovery_diagnostic(e1.rc) == "recovery_code_already_consumed");
    let e2 = identity_recovery::consume_code(st, "ZZZZ-9999");
    assert(!e2.ok && e2.rc == 2 && identity_recovery::recovery_diagnostic(e2.rc) == "recovery_code_not_found");
    let e3 = identity_recovery::consume_code(st, "bad!");
    assert(!e3.ok && e3.rc == 1 && identity_recovery::recovery_diagnostic(e3.rc) == "invalid_recovery_code_format");

    // 03: consume second code down to 0
    let r2 = identity_recovery::consume_code(st, "EFGH-5678");
    assert(r2.ok && r2.remaining == 0);
    // diagnostic coverage
    assert(identity_recovery::recovery_diagnostic(0) == "ok");
    assert(identity_recovery::recovery_diagnostic(1) == "invalid_recovery_code_format");
    assert(identity_recovery::recovery_diagnostic(2) == "recovery_code_not_found");
    assert(identity_recovery::recovery_diagnostic(3) == "recovery_code_already_consumed");
    assert(identity_recovery::recovery_diagnostic(99) == "unknown_recovery_error");
    assert(identity_recovery::recovery_diagnostic(-1) == "unknown_recovery_error");
    print("E2E OK");
}
