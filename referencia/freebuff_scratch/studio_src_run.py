"""Dump live script sources from Studio Command Bar into .freebuff/studio/live_src/."""
import re, os, sys
sys.path.insert(0, '.freebuff')
from studio_cmd import run

code = open('.freebuff/studio_src.lua', encoding='utf-8').read()
out = run(code, timeout=25.0)
chunks = {}
ends = {}
for line in out.splitlines():
    m = re.search(r'@@S\|([^|]+)\|(\d+)\|(.*?)\s+-\s+(?:Edit|Studio|Client|Server)\s*$', line)
    if m:
        chunks.setdefault(m.group(1), {})[int(m.group(2))] = m.group(3)
    m2 = re.search(r'@@SEND\|([^|]+)\|(\d+)', m.group(0) if (m := None) else line)
    if m2:
        ends[m2.group(1)] = int(m2.group(2))
print('scripts', len(chunks), 'chunks', sum(len(v) for v in chunks.values()), 'done' , bool(re.search(r'@@DONE', out)))
os.makedirs('.freebuff/studio/live_src', exist_ok=True)
manifest = []
for path, ch in chunks.items():
    keys = sorted(ch)
    s = ''.join(ch[k] for k in keys).replace('\\n', '\n')
    safe = path.strip('/').replace('/', '__')
    open(os.path.join('.freebuff/studio/live_src', safe + '.lua'), 'w', encoding='utf-8', newline='\n').write(s)
    manifest.append((path, len(s), ends.get(path)))
for p, l, e in sorted(manifest):
    print(f'{l:6d} {e!s:>6}  {p}')
