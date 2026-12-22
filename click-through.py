#!/usr/bin/env python3
"""Make Conky windows click-through by clearing their X Shape input region.

Conky 1.24.1 fails to install the empty input shape it intends for
undecorated windows, so the full-screen widget swallows desktop clicks.
This runs after Conky starts and clears ShapeInput on every Conky window.
"""
import ctypes
import os
import subprocess
import time

SHAPE_INPUT = 2
SHAPE_SET = 0
UNSORTED = 0


def conky_windows():
    try:
        out = subprocess.run(
            ["xdotool", "search", "--class", "conky"],
            capture_output=True, text=True, check=False,
        ).stdout
    except FileNotFoundError:
        return []
    return [int(x) for x in out.split()]


def main():
    x11 = ctypes.CDLL("libX11.so.6")
    xext = ctypes.CDLL("libXext.so.6")
    x11.XOpenDisplay.restype = ctypes.c_void_p
    display = x11.XOpenDisplay(os.environ.get("DISPLAY", ":0").encode())
    if not display:
        print("click-through: cannot open display")
        return

    done = set()
    deadline = time.time() + 10
    while time.time() < deadline:
        new = [w for w in conky_windows() if w not in done]
        for win in new:
            xext.XShapeCombineRectangles(
                ctypes.c_void_p(display), ctypes.c_ulong(win), SHAPE_INPUT,
                0, 0, None, 0, SHAPE_SET, UNSORTED,
            )
            done.add(win)
        if done:
            break
        time.sleep(0.3)

    print("click-through applied to:", " ".join(str(w) for w in sorted(done)) or "no window found")
    x11.XCloseDisplay(ctypes.c_void_p(display))


if __name__ == "__main__":
    main()
