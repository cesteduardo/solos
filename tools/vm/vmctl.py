#!/usr/bin/env python3
"""Controla a VM de teste da solOS pelo QMP.

  vmctl.py SOCK foto ARQ.png        tira foto da tela
  vmctl.py SOCK clique X Y          clique esquerdo em pixels da tela
  vmctl.py SOCK duplo X Y           clique duplo
  vmctl.py SOCK texto "abc"         digita texto
  vmctl.py SOCK tecla ctrl-alt-t    combinação de teclas (nomes do QEMU)
"""
import json, socket, subprocess, sys, time, os

sock_path, cmd, *args = sys.argv[1:]
s = socket.socket(socket.AF_UNIX)
s.connect(sock_path)
f = s.makefile("rw")
json.loads(f.readline())
f.write(json.dumps({"execute": "qmp_capabilities"}) + "\n"); f.flush(); json.loads(f.readline())


def qmp(execute, **arguments):
    f.write(json.dumps({"execute": execute, "arguments": arguments}) + "\n")
    f.flush()
    while True:
        r = json.loads(f.readline())
        if "return" in r or "error" in r:
            if "error" in r:
                raise SystemExit(r["error"])
            return r["return"]


def tamanho():
    tmp = "/tmp/vmctl-%d.ppm" % os.getpid()
    qmp("screendump", filename=tmp)
    with open(tmp, "rb") as h:
        h.readline()
        w, hgt = map(int, h.readline().split())
    os.remove(tmp)
    return w, hgt


def mover(x, y):
    w, h = tamanho()
    qmp("input-send-event", events=[
        {"type": "abs", "data": {"axis": "x", "value": int(x * 32767 / (w - 1))}},
        {"type": "abs", "data": {"axis": "y", "value": int(y * 32767 / (h - 1))}}])


def botao(down):
    qmp("input-send-event", events=[{"type": "btn", "data": {"down": down, "button": "left"}}])


def teclas(nomes):
    ev = lambda n, d: {"type": "key", "data": {"down": d, "key": {"type": "qcode", "data": n}}}
    qmp("input-send-event", events=[ev(n, True) for n in nomes])
    time.sleep(0.03)
    qmp("input-send-event", events=[ev(n, False) for n in reversed(nomes)])
    time.sleep(0.03)


MAPA = {" ": "spc", "-": "minus", "=": "equal", "/": "slash", ".": "dot", ",": "comma",
        ";": "semicolon", "'": "apostrophe", "\n": "ret", "\\": "backslash", "\t": "tab",
        "[": "bracket_left", "]": "bracket_right", "`": "grave_accent"}
SHIFT = {"|": "backslash", ">": "dot", "<": "comma", ":": "semicolon", "_": "minus", "+": "equal",
         '"': "apostrophe", "*": "8", "&": "7", "$": "4", "(": "9", ")": "0", "!": "1",
         "~": "grave_accent", "?": "slash", "{": "bracket_left", "}": "bracket_right",
         "#": "3", "@": "2", "%": "5", "^": "6"}

if cmd == "foto":
    tmp = args[0] + ".ppm"
    qmp("screendump", filename=os.path.abspath(tmp))
    subprocess.run(["magick", tmp, args[0]], check=True)
    os.remove(tmp)
elif cmd in ("clique", "duplo"):
    mover(float(args[0]), float(args[1]))
    time.sleep(0.15)
    for _ in range(2 if cmd == "duplo" else 1):
        botao(True); time.sleep(0.05); botao(False); time.sleep(0.08)
elif cmd == "texto":
    for c in args[0]:
        if c in MAPA: teclas([MAPA[c]])
        elif c in SHIFT: teclas(["shift", SHIFT[c]])
        elif c.isupper(): teclas(["shift", c.lower()])
        else: teclas([c])
elif cmd == "tecla":
    teclas(args[0].split("-"))
else:
    raise SystemExit(__doc__)
