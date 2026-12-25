import struct, sys, re, os

base = sys.argv[1]
out = sys.argv[2]
data = open(os.path.join(base, 'chunks.bin'), 'rb').read()
chunks = []
p = 0
while True:
    m = re.match(rb'<<<CHUNK (\d+) ([A-Z0-9]{4}) (\d+)>>>', data[p:p+40])
    if not m: break
    n, t, ln = int(m.group(1)), m.group(2).decode(), int(m.group(3))
    q = p + m.end()
    chunks.append((n, t, data[q:q+ln]))
    p = q + ln

os.makedirs(out, exist_ok=True)
count = 0
for n, t, raw in chunks:
    if t != 'PROP': continue
    nl, = struct.unpack_from('<I', raw, 4)
    if 8 + nl + 6 > len(raw): continue
    name = raw[8:8+nl]
    if name != b'Source': continue
    typ = raw[8+nl]
    slen, = struct.unpack_from('<I', raw, 8+nl+1)
    src = raw[8+nl+5:8+nl+5+slen]
    count += 1
    fn = os.path.join(out, 'script_%02d_chunk%d.lua' % (count, n))
    open(fn, 'wb').write(src)
    first = src[:70].decode('utf8', 'replace').replace('\n', ' ')
    print("script", count, "chunk", n, "len", slen, "type", typ, "::", first)
print("total", count)
