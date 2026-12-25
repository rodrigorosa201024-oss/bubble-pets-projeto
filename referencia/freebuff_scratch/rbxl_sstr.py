import struct, sys, re
import lz4.frame

path = sys.argv[1]
data = open(path, 'rb').read()
# Header 32 bytes; chunks: [type 4][clen u32][ulen u32][reserved u32][payload]
p = 32
sstr = None
while p + 16 <= len(data):
    ctype = data[p:p+4]
    clen, ulen, res = struct.unpack_from('<III', data, p+4)
    if not re.fullmatch(rb'[A-Z0-9]{4}', ctype) or p+16+clen > len(data):
        break
    if ctype == b'SSTR':
        payload = data[p+16:p+16+clen]
        try:
            sstr = lz4.frame.decompress(payload)
        except Exception as e:
            print("sstr decomp fail", e, payload[:16].hex())
        break
    p += 16 + clen

print("sstr len", len(sstr) if sstr else None)
if sstr:
    print(sstr[:64].hex())
    # try multiple layouts
    for off in (0, 4, 8):
        try:
            cnt, = struct.unpack_from('<I', sstr, off)
            print("off", off, "cnt", cnt)
            if 0 < cnt < 5000:
                q = off + 4
                for k in range(min(cnt, 8)):
                    n, = struct.unpack_from('<I', sstr, q); q += 4
                    print("  ", k, n, sstr[q:q+min(n, 70)]); q += n
        except Exception as e:
            print("off", off, "err", e)
