import re, struct, os, sys, json
data = open('.freebuff/bubble/chunks.bin','rb').read()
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

# Some PROP chunks were stored uncompressed (raw starts with zstd magic 28 b5 2f fd) -> those failed decode earlier? Check.
import zstandard as zstd
bad = 0
fixed = []
for n,t,raw in chunks:
    if t == 'PROP' and raw[:4] == b'\x28\xb5\x2f\xfd':
        try:
            raw = zstd.ZstdDecompressor().stream_reader(raw).read()
            bad += 1
        except Exception as e:
            print("still bad", n, e)
    fixed.append((n, t, raw))
print("fixed compressed PROP chunks:", bad)
chunks = fixed
open('.freebuff/bubble/chunks_fixed.bin','wb').write(b''.join(b'<<<CHUNK %d %s %d>>>' % (n, t.encode(), len(r)) + r for n,t,r in chunks))
