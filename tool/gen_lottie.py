#!/usr/bin/env python3
"""Generates the two bundled Lottie animations (original artwork, brand colours).

  assets/lottie/confetti.json      falling confetti for badge celebrations
  assets/lottie/success_tick.json  green circle + drawn tick for confirmations

Run: python3 tool/gen_lottie.py
"""
import json
import random

COLOURS = ['#FFC233', '#FF6B3D', '#2563EB', '#15803D', '#7C3AED']


def rgb(hex_):
    h = hex_.lstrip('#')
    return [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)] + [1]


def kf(t, s, ease=True):
    k = {'t': t, 's': s}
    if ease:
        n = len(s)
        k['i'] = {'x': [0.4] * n, 'y': [1] * n}
        k['o'] = {'x': [0.6] * n, 'y': [0] * n}
    return k


def static(v):
    return {'a': 0, 'k': v}


def transform(**over):
    t = {'o': static(100), 'r': static(0), 'p': static([0, 0, 0]), 'a': static([0, 0, 0]), 's': static([100, 100, 100])}
    t.update(over)
    return t


def group(items):
    return {'ty': 'gr', 'it': items + [{
        'ty': 'tr', 'p': static([0, 0]), 'a': static([0, 0]), 's': static([100, 100]), 'r': static(0), 'o': static(100),
    }]}


def layer(ind, name, ks, shapes, op):
    return {'ddd': 0, 'ind': ind, 'ty': 4, 'nm': name, 'sr': 1, 'ks': ks, 'ao': 0, 'shapes': shapes, 'ip': 0, 'op': op, 'st': 0, 'bm': 0}


def confetti():
    rnd = random.Random(7)
    w = h = 400
    op = 84  # under 1.5 s at 60 fps
    layers = []
    for i in range(18):
        x0 = rnd.uniform(10, w - 10)
        delay = rnd.randint(0, 16)
        dur = rnd.randint(54, 68)
        end = min(delay + dur, op)
        sway = rnd.uniform(-60, 60)
        mid = delay + (end - delay) // 2
        pos = {'a': 1, 'k': [
            kf(delay, [x0, -20, 0]),
            kf(mid, [x0 + sway, h * 0.5, 0]),
            {'t': end, 's': [x0 - sway * 0.4, h + 30, 0]},
        ]}
        spin = rnd.choice([-1, 1]) * rnd.uniform(360, 900)
        rot = {'a': 1, 'k': [kf(delay, [0]), {'t': end, 's': [spin]}]}
        flip = {'a': 1, 'k': [kf(delay, [100, 100, 100]), kf((delay + end) // 2, [100, -100, 100]), {'t': end, 's': [100, 100, 100]}]}
        opacity = {'a': 1, 'k': [kf(delay, [100]), kf(end - 12, [100]), {'t': end, 's': [0]}]}
        colour = rgb(COLOURS[i % len(COLOURS)])
        if i % 3 == 0:
            shape = {'ty': 'el', 'd': 1, 's': static([9, 9]), 'p': static([0, 0])}
        else:
            shape = {'ty': 'rc', 'd': 1, 's': static([rnd.uniform(6, 10), rnd.uniform(12, 18)]), 'p': static([0, 0]), 'r': static(2)}
        shapes = [group([shape, {'ty': 'fl', 'c': static(colour), 'o': static(100), 'r': 1}])]
        layers.append(layer(i + 1, f'piece {i + 1}', transform(o=opacity, r=rot, p=pos, s=flip), shapes, op))
    return {'v': '5.7.4', 'fr': 60, 'ip': 0, 'op': op, 'w': w, 'h': h, 'nm': 'confetti', 'ddd': 0, 'assets': [], 'layers': layers}


def success_tick():
    w = h = 200
    op = 60
    circle_scale = {'a': 1, 'k': [kf(0, [0, 0, 100]), kf(16, [112, 112, 100]), {'t': 24, 's': [100, 100, 100]}]}
    circle = layer(2, 'circle', transform(p=static([100, 100, 0]), s=circle_scale), [
        group([{'ty': 'el', 'd': 1, 's': static([150, 150]), 'p': static([0, 0])}, {'ty': 'fl', 'c': static(rgb('#15803D')), 'o': static(100), 'r': 1}]),
    ], op)
    path = {'ty': 'sh', 'ks': static({'i': [[0, 0]] * 3, 'o': [[0, 0]] * 3, 'v': [[-34, 2], [-10, 26], [38, -24]], 'c': False})}
    stroke = {'ty': 'st', 'c': static([1, 1, 1, 1]), 'o': static(100), 'w': static(14), 'lc': 2, 'lj': 2}
    trim = {'ty': 'tm', 's': static(0), 'e': {'a': 1, 'k': [kf(16, [0]), {'t': 38, 's': [100]}]}, 'o': static(0), 'm': 1}
    tick = layer(1, 'tick', transform(p=static([100, 100, 0])), [group([path, stroke]), trim], op)
    return {'v': '5.7.4', 'fr': 60, 'ip': 0, 'op': op, 'w': w, 'h': h, 'nm': 'success tick', 'ddd': 0, 'assets': [], 'layers': [tick, circle]}


for name, data in (('confetti', confetti()), ('success_tick', success_tick())):
    with open(f'assets/lottie/{name}.json', 'w') as f:
        json.dump(data, f, separators=(',', ':'))
    print(f'wrote assets/lottie/{name}.json')
