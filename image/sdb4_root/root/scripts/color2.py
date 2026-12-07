#!/usr/bin/env python3

import mmap
import os
import struct
import sys

FB = '/dev/fb0'

if len(sys.argv) != 3:
    print(f'usage: {sys.argv[0]} x y')
    sys.exit(1)

x = int(sys.argv[1])
y = int(sys.argv[2])

WIDTH = 480
HEIGHT = 640
BPP = 4  # XR24/XRGB8888

if not (0 <= x < WIDTH and 0 <= y < HEIGHT):
    print('out of range')
    sys.exit(1)

fd = os.open(FB, os.O_RDWR)

size = WIDTH * HEIGHT * BPP

fb = mmap.mmap(fd, size, mmap.MAP_SHARED, mmap.PROT_WRITE | mmap.PROT_READ)

# clear screen black
fb[:] = b'\x00' * size

# white pixel
offset = (y * WIDTH + x) * BPP

# little-endian XR24
# B G R X
fb[offset:offset + 4] = bytes((255, 255, 255, 0))

fb.flush()

input('enter to exit...')

fb.close()
os.close(fd)

