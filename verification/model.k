import std;
import config_profile from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let names = ["base", "test", "prod", "missing"]; let values = ["A", "B", "C"]; var k = 0;
    for mask in 8 { for choice in 4 { for parent in 4 {
        let profiles = [config_profile::Profile { name: "base", .. }, config_profile::Profile { name: "test", parent: "base", .. }, config_profile::Profile { name: "prod", parent: names[parent], line: 7 }];
        var fields: config_profile::Field[>..] = []; for i in 3 { if ((mask >> i) & 1) == 1 { fields.push(config_profile::Field { profile: names[i], entry: config_profile::Entry { key: "x", value: values[i], line: i + 1, .. } }); } }
        var out: config_profile::Entry[>..] = []; out.push(config_profile::Entry { key: "old", .. }); var err = config_profile::Problem { .. };
        let rc = config_profile::select_profile(profiles[..], fields, names[choice], out, err); let want = choice < 3 && (choice != 2 || parent < 2);
        var ok = out.len == 1 && out[0].key[..] == "old" && rc == (if choice == 2 && parent == 2 { 4 } else { 3 });
        if want {
            var winner = -1; if (mask & 1) != 0 { winner = 0; }
            if (choice == 1 || (choice == 2 && parent == 1)) && (mask & 2) != 0 { winner = 1; }
            if choice == 2 && (mask & 4) != 0 { winner = 2; }
            if winner < 0 { ok = out.len == 0; } else { ok = out.len == 1 && out[0].value[..] == values[winner] && out[0].line == winner + 1 && out[0].layer == (if winner == 2 { parent + 1 } else { winner }); }
        }
        law(k, want, rc == 0, ok); k += 1;
    } } }
    let ps = [config_profile::Profile { name: "base", .. }, config_profile::Profile { name: "dev", parent: "base", .. }, config_profile::Profile { name: "ci", parent: "dev", .. }];
    law(k, true, config_profile::has_profile(ps[..], "ci"), config_profile::profile_depth(ps[..], "ci") == 2 && config_profile::is_ancestor(ps[..], "base", "ci") && !config_profile::is_ancestor(ps[..], "ci", "base"));
}
