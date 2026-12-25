import struct, sys, re, zlib
import lz4.frame as lz4f

def lz4_block_decompress(src, ulen=None):
    # LZ4 raw block decoder (pure python)
    out = bytearray()
    i = 0
    n = len(src)
    while i < n:
        token = src[i]; i += 1
        lit = token >> 4
        if lit == 15:
            while True:
                b = src[i]; i += 1
                lit += b
                if b != 255: break
        out += src[i:i+lit]; i += lit
        if i >= n: break
        off = src[i] | (src[i+1] << 8); i += 2
        if off == 0 or off > len(out):
            raise ValueError("bad offset %d at %d" % (off, i))
        mlen = (token & 15) + 4
        if (token & 15) == 15:
            while True:
                b = src[i]; i += 1
                mlen += b
                if b != 255: break
        start = len(out) - off
        for k in range(mlen):
            out.append(out[start + k])
    return bytes(out)

def lz4_stream_decompress(src):
    # parse LZ4 frame(s)
    out = bytearray()
    i = 0
    while i + 4 <= len(src):
        magic = struct.unpack_from('<I', src, i)[0]
        if magic != 0x184D2204:
            break
        i += 4
        flg = src[i]; bd = src[i+1]; i += 2
        ver = (flg >> 6) & 3
        b_indep = (flg >> 5) & 1
        b_checksum = (flg >> 4) & 1
        c_size = (flg >> 3) & 1
        c_checksum = (flg >> 2) & 1
        dict_id = (flg >> 0) & 1
        if c_size: i += 8
        if dict_id: i += 4
        i += 1  # header checksum
        while True:
            bsize, = struct.unpack_from('<I', src, i); i += 4
            if bsize == 0:
                break
            uncomp = bsize & 0x7fffffff
            comp = bsize & 0x80000000
            block = src[i:i+uncomp]
            i += uncomp
            if comp:
                out += lz4_block_decompress(block)
            else:
                out += block
            if b_checksum: i += 4
        if c_checksum: i += 4
    return bytes(out)

def decomp(payload):
    try:
        return lz4_stream_decompress(payload)
    except Exception as e:
        try:
            return lz4f.decompress(payload)
        except Exception as e2:
            print("DECOMP FAIL", e, e2, payload[:16].hex())
            return payload

if __name__ == '__main__':
    path = sys.argv[1]; out = sys.argv[2]
    data = open(path, 'rb').read()
    p = 32
    sstr = None
    chunks = []
    while p + 16 <= len(data):
        ctype = data[p:p+4]
        clen, ulen, res = struct.unpack_from('<III', data, p+4)
        if not re.fullmatch(rb'[A-Z0-9]{4}', ctype) or p+16+clen > len(data):
            print("stop", hex(p), ctype, clen); break
        payload = data[p+16:p+16+clen]
        raw = payload
        if clen != ulen or ctype in (b'SSTR',):
            try:
                raw = lz4_stream_decompress(payload)
            except Exception as e:
                print("FAIL", ctype, e); raw = payload
        chunks.append((ctype, raw))
        p += 16 + clen
        if ctype in (b'END\0', b'END '):
            break
    print("chunks", len(chunks), "sizes", {c[0]: sum(1 for x in chunks if x[0]==c[0]) for c in chunks})
    with open(out, 'wb') as f:
        for i, (ctype, raw) in enumerate(chunks):
            if ctype == b'SSTR':
                sstr = raw; continue
            if ctype == b'INST':
                f.write(b"\n## INST %d: " % i + raw + b"\n")
            elif ctype == b'PRNT':
                f.write(b"\n## PRNT %d len=%d: " % (i, len(raw)) + raw[:80].hex().encode() + b"\n")
            elif ctype == b'PROP':
                # property chunk: extract printable utf-8 runs of length >=4
                for m in re.finditer(rb'[\x09\x0a\x0d\x20-\x7e\xc2-\xf4][\x09\x0a\x0d\x20-\x7e\x80-\xbf]{3,}', raw):
                    f.write(b"\n--- [" + ctype + b" " + str(i).encode() + b"] " + m.group(0)[:20000] + b"\n")
    if sstr is not None:
        open(out + '.sstr', 'wb').write(sstr)
        print("sstr len", len(sstr), sstr[:32].hex())
