#!/usr/bin/env python3

import os
import sys
import fcntl
import termios
import tty
import errno
import time

fd = os.open("/dev/tty1", os.O_RDWR)

old = termios.tcgetattr(sys.stdin.fileno())
tty.setraw(sys.stdin.fileno())

try:
    while True:
        ch = os.read(sys.stdin.fileno(), 1)
        if not ch:
            break
        if ch == b'\x1d':  # Ctrl-]
            break
        for attempt in range(20):
            try:
                fcntl.ioctl(fd, termios.TIOCSTI, ch)
                break
            except OSError as exc:
                if exc.errno != errno.EIO or attempt > 19:
                    raise
                # login() calls vhangup(), invalidating the old tty handle.
                os.close(fd)
                time.sleep(0.05)
                fd = os.open("/dev/tty1", os.O_RDWR | os.O_NOCTTY)
finally:
    termios.tcsetattr(sys.stdin.fileno(), termios.TCSADRAIN, old)
    os.close(fd)

