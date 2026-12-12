import std;
import config_profile from "..";
fn main() {
    var p = [config_profile::Profile { name: "base", .. }, config_profile::Profile { name: "dev", parent: "base", line: 2 }, config_profile::Profile { name: "ci", parent: "dev", line: 3 }];
    var f = [config_profile::Field { profile: "base", entry: config_profile::Entry { key: "db", value: "base", line: 1, .. } }, config_profile::Field { profile: "dev", entry: config_profile::Entry { key: "db", value: "local", line: 3, .. } }, config_profile::Field { profile: "ci", entry: config_profile::Entry { key: "debug", value: "false", line: 6, .. } }];
    var rows: config_profile::Entry[>..] = []; var e = config_profile::Problem { .. };
    assert(config_profile::select_profile(p[..], f[..], "ci", rows, e) == 0 && rows.len == 2 && rows[0].value[..] == "local" && rows[0].layer == 1 && rows[1].layer == 2 && rows[1].line == 6);
    p[0].parent = "ci"; assert(config_profile::profile_diagnostic(config_profile::select_profile(p[..], f[..], "ci", rows, e)) == "inheritance cycle" && rows.len == 2);
    p[0].parent = ""; f[2].profile = "dev"; f[2].entry.key = "db";
    assert(config_profile::select_profile(p[..], f[..], "ci", rows, e) == 2 && e.key[..] == "db" && e.line == 6 && rows[1].value[..] == "false");
    assert(config_profile::select_profile(p[..], f[..], "base", rows, e) == 0 && rows.len == 1 && rows[0].value[..] == "base");
    assert(config_profile::select_profile(p[..], f[0..0], "dev", rows, e) == 0 && rows.len == 0); print("E2E OK");
}
