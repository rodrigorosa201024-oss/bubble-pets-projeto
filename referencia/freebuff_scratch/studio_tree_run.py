"""Run .freebuff/studio_tree.lua in Studio Command Bar and save reassembled tree JSON."""
import re, sys, json, time
sys.path.insert(0, '.freebuff')
from studio_cmd import run

code = open('.freebuff/studio_tree.lua', encoding='utf-8').read()
out = run(code, timeout=25.0)
chunks = {}
end_total = None
for line in out.splitlines():
    m = re.search(r'@@T\|(\d+)\|(.*?)\s+-\s+(?:Edit|Studio|Client|Server)\s*$', line)
    if m:
        chunks[int(m.group(1))] = m.group(2)
    m2 = re.search(r'@@TEND\|(\d+)\|(\d+)', line)
    if m2:
        end_total = int(m2.group(2))
print('chunks', len(chunks), 'end_total', end_total)
if chunks:
    keys = sorted(chunks)
    js = ''.join(chunks[k] for k in keys)
    print('joined len', len(js))
    try:
        data = json.loads(js)
        open('.freebuff/studio/tree.json', 'w', encoding='utf-8').write(js)
        print('OK parsed; roots:', [x['n'] for x in data])
    except Exception as ex:
        print('JSONERR', ex)
        print(repr(js[:200]))
        print(repr(js[-300:]))
        open('.freebuff/studio/tree_raw.txt', 'w', encoding='utf-8').write(js)
else:
    print(out[-1500:])
