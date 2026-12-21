namespace config_profile;
import std;
struct Entry { key: u8[..127] = "", value: u8[..1023] = "", layer: i64 = 0, line: i64 = 0 }
struct Problem { key: u8[..127] = "", line: i64 = 0, layer: i64 = 0 }
inline fn problem(err: Problem&, key: const u8[:], line: i64, layer: i64, code: i64) -> i64 {
    err.key = key[0..(if key.len > 127 { 127 } else { key.len })]; err.line = line; err.layer = layer; return code;
}
inline fn valid_key(key: const u8[:]) -> bool {
    if key.len == 0 || key.len > 127 { return false; }
    var first = true; for c in key {
        if c == 46 { if first { return false; } first = true; continue; }
        if c != 95 && !ascii::is_alpha(c) && (first || (c != 45 && !ascii::is_digit(c))) { return false; } first = false;
    }
    return !first;
}
inline fn lookup(rows: const Entry[:], key: const u8[:]) -> i64 {
    for i in rows.len { if rows[i].key[..] == key { return i; } } return -1;
}
fn check_rows(rows: const Entry[:], err: Problem&) -> i64 {
    for i in rows.len { let r = rows[i];
        if r.layer < 0 || r.line < 0 || !valid_key(r.key[..]) || contains(r.value[..], 0) { return problem(err, r.key[..], r.line, r.layer, 1); }
        if lookup(rows[0..i], r.key[..]) >= 0 { return problem(err, r.key[..], r.line, r.layer, 2); }
    } return 0;
}
struct Profile { name: u8[..127], parent: u8[..127] = "", line: i64 = 0 }
struct Field { profile: u8[..127], entry: Entry }
inline fn profile_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid entry"; } if rc == 2 { return "duplicate key"; } if rc == 3 { return "unknown profile"; } if rc == 4 { return "inheritance cycle"; } return "invalid declaration"; }
inline fn find(profiles: const Profile[:], name: const u8[:]) -> i64 { for i in profiles.len { if profiles[i].name[..] == name { return i; } } return -1; }
// Materialize only ancestors of the selected profile. Layer zero is the oldest ancestor.
fn select_profile(profiles: const Profile[:], fields: const Field[:], name: const u8[:], out: Entry[>..]&, err: Problem&) -> i64 {
    for i in profiles.len { let p = profiles[i];
        if p.line < 0 || !valid_key(p.name[..]) || (p.parent.len > 0 && !valid_key(p.parent[..])) || find(profiles[0..i], p.name[..]) >= 0 { return problem(err, p.name[..], p.line, -1, 5); }
    }
    var chain: i64[>..] = []; var index = find(profiles, name); if index < 0 { return problem(err, name, 0, -1, 3); }
    loop {
        let p = profiles[index]; for j in chain { if j == index { return problem(err, p.name[..], p.line, -1, 4); } }
        chain.push(index); if p.parent.len == 0 { break; }
        index = find(profiles, p.parent[..]); if index < 0 { return problem(err, p.parent[..], p.line, -1, 3); }
    }
    for f in fields { if find(profiles, f.profile[..]) < 0 { return problem(err, f.profile[..], f.entry.line, -1, 3); } }
    var next: Entry[>..] = [];
    for layer in chain.len { let profile = profiles[chain[chain.len - 1 - layer]];
        for f in fields { if f.profile[..] != profile.name[..] { continue; }
            var entry = f.entry; entry.layer = layer;
            if !valid_key(entry.key[..]) || entry.line < 0 || contains(entry.value[..], 0) { return problem(err, entry.key[..], entry.line, layer, 1); }
            let old = lookup(next, entry.key[..]);
            if old < 0 { next.push(entry); } else {
                if next[old].layer == layer { return problem(err, entry.key[..], entry.line, layer, 2); } next[old] = entry;
            }
        } }
    out.clear(); out.append(next); return 0;
}
