"""Run a Luau command in the open Roblox Studio Command Bar via UIA and capture Output."""
import sys, time
from pywinauto import Desktop


def get_edits():
    w = Desktop(backend='uia').window(process=16428)
    return w, w.descendants(control_type='Edit')


def run(code: str, timeout=8.0):
    w, edits = get_edits()
    cmd = edits[0]
    before = edits[1].get_value() if len(edits) > 1 else ''
    cmd.set_edit_text(code)
    time.sleep(0.3)
    btn = [b for b in w.descendants(control_type='Button') if b.automation_id() == 'multiLineRunButtonContainer.commandBarRunButton']
    if btn:
        btn[0].invoke()
    else:
        raise RuntimeError('Run button not found')
    out = before
    t0 = time.time()
    while time.time() - t0 < timeout:
        time.sleep(0.4)
        w, edits = get_edits()
        out = edits[1].get_value()
        if len(out) > len(before):
            time.sleep(0.4)
            w, edits = get_edits()
            out = edits[1].get_value()
            return out[len(before):]
    return out[len(before):]


if __name__ == '__main__':
    code = sys.argv[1] if len(sys.argv) > 1 else 'print("HELLOTEST")'
    print(run(code))
