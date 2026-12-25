import re, struct, os, sys, json
data = open('.freebuff/bubble/chunks_fixed.bin','rb').read()
chunks = []
p = 0
while True:
    m = re.match(rb'<<<CHUNK (\d+) ([A-Z0-9]{4}) (\d+)>>>', data[p:p+40])
    if not m: break
    n, t, ln = int(m.group(1)), m.group(2).decode(), int(m.group(3))
    q = p + m.end()
    chunks.append((n, t, data[q:q+ln]))
    p = q + ln

classes = {}
inst_count = {}
for n,t,raw in chunks:
    if t != 'INST': continue
    cid, = struct.unpack_from('<I', raw, 0)
    nl, = struct.unpack_from('<I', raw, 4)
    name = raw[8:8+nl].decode()
    cnt, = struct.unpack_from('<I', raw, 8+nl+1)
    inst_count[cid] = cnt
    classes[cid] = name

# Parse string props and refs
str_props = {}
ref_props = {}
bad_chunks = 0
for n,t,raw in chunks:
    if t != 'PROP': continue
    if len(raw) < 8: continue
    cid, = struct.unpack_from('<I', raw, 0)
    if cid not in classes:
        bad_chunks += 1; continue
    cnt = inst_count.get(cid, 0)
    nl, = struct.unpack_from('<I', raw, 4)
    if nl > 100 or 8+nl+1 > len(raw):
        bad_chunks += 1; continue
    pname = raw[8:8+nl].decode('utf8', 'replace')
    typ = raw[8+nl]
    q = 8+nl+1
    if typ == 1:
        vals = []
        ok = True
        for i in range(cnt):
            if q+4 > len(raw): ok=False; break
            sl, = struct.unpack_from('<I', raw, q); q += 4
            if q+sl > len(raw): ok=False; break
            vals.append(raw[q:q+sl]); q += sl
        if ok:
            str_props.setdefault((cid, pname), []).extend(vals)
        else:
            bad_chunks += 1
    elif typ == 0x13:  # Ref: u32 per instance? check length
        if q + 4*cnt <= len(raw):
            vals = list(struct.unpack_from('<%dI' % cnt, raw, q))
            ref_props.setdefault((cid, pname), []).extend(vals)
    elif typ == 2:
        pass
print("bad chunks", bad_chunks)
names = {}
for (cid, pname), vals in str_props.items():
    if pname == 'Name':
        names[classes[cid]] = [v.decode('utf8','replace') for v in vals]
print(json.dumps({k: v[:20] for k, v in names.items()}, ensure_ascii=False, indent=1)[:4000])
# save full String props to a text file
with open('.freebuff/bubble/strprops.txt', 'w', encoding='utf8') as f:
    for (cid, pname) in sorted(str_props, key=lambda x: (classes[x[0]], x[1])):
        vals = str_props[(cid, pname)]
        f.write("\n=== %s . %s (%d values)\n" % (classes[cid], pname, len(vals)))
        for i, v in enumerate(vals):
            s = v.decode('utf8', 'replace')
            if len(s) > 300: s = s[:300] + '...<%d bytes>' % len(v)
            f.write("  [%d] %r\n" % (i, s))
with open('.freebuff/bubble/refprops.txt', 'w', encoding='utf8') as f:
    for (cid, pname), vals in sorted(ref_props.items(), key=lambda x: (classes[x[0][0]], x[0][1])):
        f.write("%s . %s (%d): %s\n" % (classes[cid], pname, len(vals), vals[:50]))
print("saved strprops/refprops")
