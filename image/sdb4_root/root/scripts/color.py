#!/usr/bin/env python3

import os
import sys

WIDTH = 480
HEIGHT = 640
FB = '/dev/fb0'


'''
COLORS = {
    'black':   (0,   0,   0),
    'white':   (255, 255, 255),
    'red':     (255, 0,   0),
    'green':   (0,   255, 0),
    'blue':    (0,   0,   255),
    'yellow':  (255, 255, 0),
    'cyan':    (0,   255, 255),
    'magenta': (255, 0,   255),
}

if len(sys.argv) != 2:
    print(f'usage: {sys.argv[0]} <color>')
    print('colors:', ', '.join(COLORS))
    sys.exit(1)

name = sys.argv[1].lower()

if name not in COLORS:
    print(f'unknown color: {name}')
    sys.exit(1)

r, g, b = COLORS[name]
'''

r, g, b = int(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3])

pixel = bytes((r, g, b, 0))
with open('/dev/fb0', 'wb') as f:
    f.write(pixel * WIDTH * HEIGHT)
