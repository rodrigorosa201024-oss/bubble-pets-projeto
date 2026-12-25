import re, struct, sys, json

# Parse RBXL binary into an instance tree with names, classes, parents and key props.
orig = open('Bubble Pets.rbxl', 'rb').read()
# Header
p = 32
raw_chunks = []
import zstandard as zstd
def zdec(b, ulen):
    try:
        return zstd.ZstdDecompressor().decompress(b, max_output_size=max(ulen, 1))
    except Exception:
        return zstd.ZstdDecompressor().stream_reader(b).read()

while p + 16 <= len(orig):
    ctype = orig[p:p+4]
    clen, ulen, res = struct.unpack_from('<III', orig, p+4)
    if not re.fullmatch(rb'[A-Z0-9]{4}', ctype):
        break
    payload = orig[p+16:p+16+clen]
    raw = zdec(payload, ulen) if ctype != b'END\0' else b''
    raw_chunks.append((ctype.decode('latin1'), raw))
    p += 16 + clen
    if ctype in (b'END\0', b'END '):
        break

# INST chunks
insts = []  # list of dicts per class entry
for t, raw in raw_chunks:
    if t != 'INST': continue
    cid, = struct.unpack_from('<I', raw, 0)
    nl, = struct.unpack_from('<I', raw, 4)
    name = raw[8:8+nl].decode('utf8')
    fmt = raw[8+nl]
    cnt, = struct.unpack_from('<I', raw, 8+nl+1)
    q = 8+nl+5
    # In this format, the "count" field is actually object format? Let's test: after count there are ids.
    insts.append(dict(cid=cid, name=name, fmt=fmt, cnt=cnt, q=q, raw=raw, n=None))
    print("INST", cid, name, "fmt", fmt, "cnt", cnt, "rest", len(raw)-q)

print("total instances by cnt:", sum(i['cnt'] for i in insts))
print("total rest bytes:", sum(len(i['raw'])-i['q'] for i in insts))
