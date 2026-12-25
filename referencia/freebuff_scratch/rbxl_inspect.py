import re, struct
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

for idx in (1,2,3,4,35,96):
    n,t,raw = chunks[idx]
    print("== chunk", idx, t, "len", len(raw))
    print(raw.hex())
    print(list(raw))
