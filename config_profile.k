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
    for i in rows.len {
        if rows[i].layer < 0 || rows[i].line < 0 || !valid_key(rows[i].key[..]) || contains(rows[i].value[..], 0) {
            return problem(err, rows[i].key[..], rows[i].line, rows[i].layer, 1);
        }
        if lookup(rows[0..i], rows[i].key[..]) >= 0 {
            return problem(err, rows[i].key[..], rows[i].line, rows[i].layer, 2);
        }
    } return 0;
}
struct Profile { name: u8[..127], parent: u8[..127] = "", line: i64 = 0 }
struct Field { profile: u8[..127], entry: Entry }
inline fn profile_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid entry"; } if rc == 2 { return "duplicate key"; } if rc == 3 { return "unknown profile"; } if rc == 4 { return "inheritance cycle"; } return "invalid declaration"; }
inline fn find(profiles: const Profile[:], name: const u8[:]) -> i64 { for i in profiles.len { if profiles[i].name[..] == name { return i; } } return -1; }
inline fn has_profile(profiles: const Profile[:], name: const u8[:]) -> bool { return find(profiles, name) >= 0; }
fn profile_depth(profiles: const Profile[:], name: const u8[:]) -> i64 {
    var idx = find(profiles, name);
    if idx < 0 { return -1; }
    var depth = 0;
    while depth <= profiles.len {
        if profiles[idx].parent.len == 0 { return depth; }
        idx = find(profiles, profiles[idx].parent[..]);
        if idx < 0 { return -1; }
        depth += 1;
    }
    return -1;
}
fn is_ancestor(profiles: const Profile[:], ancestor: const u8[:], child: const u8[:]) -> bool {
    var idx = find(profiles, child);
    var steps = 0;
    while idx >= 0 && steps <= profiles.len {
        if profiles[idx].name[..] == ancestor { return true; }
        if profiles[idx].parent.len == 0 { return false; }
        idx = find(profiles, profiles[idx].parent[..]);
        steps += 1;
    }
    return false;
}
// Materialize only ancestors of the selected profile. Layer zero is the oldest ancestor.
fn select_profile(profiles: const Profile[:], fields: const Field[:], name: const u8[:], out: Entry[>..]&, err: Problem&) -> i64 {
    for i in profiles.len {
        if profiles[i].line < 0 || !valid_key(profiles[i].name[..]) || (profiles[i].parent.len > 0 && !valid_key(profiles[i].parent[..])) || find(profiles[0..i], profiles[i].name[..]) >= 0 {
            return problem(err, profiles[i].name[..], profiles[i].line, -1, 5);
        }
    }
    var chain: i64[>..] = []; var index = find(profiles, name); if index < 0 { return problem(err, name, 0, -1, 3); }
    loop {
        for j in chain { if j == index { return problem(err, profiles[index].name[..], profiles[index].line, -1, 4); } }
        chain.push(index); if profiles[index].parent.len == 0 { break; }
        let next_idx = find(profiles, profiles[index].parent[..]); if next_idx < 0 { return problem(err, profiles[index].parent[..], profiles[index].line, -1, 3); }
        index = next_idx;
    }
    for fi in fields.len { if find(profiles, fields[fi].profile[..]) < 0 { return problem(err, fields[fi].profile[..], fields[fi].entry.line, -1, 3); } }
    var next: Entry[>..] = [];
    for layer in chain.len {
        let pname = profiles[chain[chain.len - 1 - layer]].name[..];
        for fi in fields.len {
            if fields[fi].profile[..] != pname { continue; }
            if !valid_key(fields[fi].entry.key[..]) || fields[fi].entry.line < 0 || contains(fields[fi].entry.value[..], 0) {
                return problem(err, fields[fi].entry.key[..], fields[fi].entry.line, layer, 1);
            }
            let old = lookup(next, fields[fi].entry.key[..]);
            if old < 0 {
                var entry = fields[fi].entry; entry.layer = layer;
                next.push(entry);
            } else {
                if next[old].layer == layer { return problem(err, fields[fi].entry.key[..], fields[fi].entry.line, layer, 2); }
                next[old] = fields[fi].entry;
                next[old].layer = layer;
            }
        }
    }
    out.clear(); out.append(next); return 0;
}
