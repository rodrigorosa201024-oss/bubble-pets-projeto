import struct, sys, re, os
import zstandard as zstd

def zdec(b, ulen):
    try:
        return zstd.ZstdDecompressor().decompress(b, max_output_size=max(ulen, 1))
    except Exception:
        try:
            return zstd.ZstdDecompressor().stream_reader(b).read()
        except Exception as e:
            return None

def parse(path):
    data = open(path, 'rb').read()
    p = 32
    chunks = []
    while p + 16 <= len(data):
        ctype = data[p:p+4]
        clen, ulen, res = struct.unpack_from('<III', data, p+4)
        if not re.fullmatch(rb'[A-Z0-9]{4}', ctype) or p+16+clen > len(data):
            print("stop", hex(p), ctype, clen); break
        payload = data[p+16:p+16+clen]
        raw = payload
        if clen != ulen or (ctype == b'SSTR' and ulen != 0):
            r = zdec(payload, ulen)
            if r is None:
                print("DECOMP FAIL", ctype, clen, ulen, payload[:20].hex()); r = payload
            raw = r
        chunks.append((ctype, raw))
        p += 16 + clen
        if ctype in (b'END\0', b'END '):
            break
    return chunks

if __name__ == '__main__':
    path, outbase = sys.argv[1], sys.argv[2]
    chunks = parse(path)
    print("chunks", len(chunks), {c[0].decode(): sum(1 for x in chunks if x[0] == c[0]) for c in chunks})
    # SSTR inspect
    sstr = next((r for t, r in chunks if t == b'SSTR'), b'')
    print("sstr head", sstr[:64].hex())
    # parse sstr: guess u32 version + u32 count
    for off in (0, 4, 8):
        try:
            a, b = struct.unpack_from('<II', sstr, off)
            print("off", off, a, b)
        except Exception as e:
            pass
    # dump readable text from PROP chunks and INST class names
    os.makedirs(outbase, exist_ok=True)
    with open(outbase + '/text.txt', 'wb') as f:
        # sstr as length-prefixed strings extraction: scan for runs
        for t, r in chunks:
            pass
    insts = [(i, t, r) for i, (t, r) in enumerate(chunks) if t == b'INST']
    with open(outbase + '/inst.txt', 'wb') as f:
        for i, t, r in insts:
            f.write(b"INST %d: " % i + r[:200] + b"\n")
    props = [(i, r) for i, (t, r) in enumerate(chunks) if t == b'PROP']
    with open(outbase + '/props_text.txt', 'wb') as f:
        for i, r in props:
            f.write(b"\n\n########## PROP CHUNK %d (len %d) ##########\n" % (i, len(r)))
            for m in re.finditer(rb'[\x09\x0a\x0d\x20-\x7e\xc2-\xf4][\x09\x0a\x0d\x20-\x7e\x80-\xbf]{3,}', r):
                s = m.group(0)
                f.write(s + b"\n@@@\n")
    # save all chunks raw for deeper parse
    with open(outbase + '/chunks.bin', 'wb') as f:
        for i, (t, r) in enumerate(chunks):
            f.write(b"<<<CHUNK %d %s %d>>>" % (i, t, len(r)))
            f.write(r)
    print("wrote to", outbase)
