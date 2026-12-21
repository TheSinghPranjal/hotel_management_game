"""Synthesizes every original sound used by My Happy Hotel (mono 22.05 kHz WAV).
Usage: python3 tool/generate_audio.py assets/audio"""
import math, random, struct, sys, wave, os

SR = 22050
random.seed(11)

def write(path, samples, gain=0.8):
    peak = max(1e-6, max(abs(s) for s in samples))
    k = gain / peak
    with wave.open(path, 'w') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b''.join(struct.pack('<h', int(max(-1, min(1, s * k)) * 32767)) for s in samples))

def env(i, n, a=0.005, r=None):
    t = i / SR
    at = min(1.0, t / a) if a > 0 else 1.0
    if r is None:
        return at
    return at * math.exp(-t / r)

def tone(freq, dur, decay=0.3, partials=((1, 1.0),), attack=0.004, vib=0.0):
    n = int(dur * SR)
    out = []
    for i in range(n):
        t = i / SR
        f = freq * (1 + vib * math.sin(2 * math.pi * 5 * t))
        s = sum(a * math.sin(2 * math.pi * f * m * t) for m, a in partials)
        out.append(s * env(i, n, attack, decay))
    return out

def noise(dur, decay=0.2, lp=0.5, attack=0.002):
    n = int(dur * SR); out = []; y = 0
    for i in range(n):
        y = y + lp * (random.uniform(-1, 1) - y)
        out.append(y * env(i, n, attack, decay))
    return out

def mix(*tracks):
    n = max(int(off * SR) + len(t) for t, off in tracks)
    out = [0.0] * n
    for t, off in tracks:
        o = int(off * SR)
        for i, s in enumerate(t):
            out[o + i] += s
    return out

def sweep(f0, f1, dur, decay=0.3):
    n = int(dur * SR); out = []; ph = 0
    for i in range(n):
        f = f0 + (f1 - f0) * i / n
        ph += 2 * math.pi * f / SR
        out.append(math.sin(ph) * env(i, n, 0.005, decay))
    return out

def main(d):
    os.makedirs(d, exist_ok=True)
    bell = [(1, 1), (2.76, .5), (5.4, .25), (8.9, .1)]
    write(f'{d}/bell.wav', tone(1320, 1.4, .45, bell))
    write(f'{d}/door.wav', mix((noise(.35, .12, .08), 0), (sweep(220, 160, .3, .15), .05)))
    write(f'{d}/footsteps.wav', mix(*[(noise(.12, .03, .15), k * .28) for k in range(4)]), .5)
    write(f'{d}/elevator.wav', mix((tone(880, .9, .4, [(1, 1), (2, .2)]), 0), (tone(1108, 1.1, .5, [(1, 1), (2, .2)]), .22)))
    trolley = mix((noise(1.0, 2.0, .05), 0), *[(noise(.03, .01, .6), k * .125) for k in range(8)])
    write(f'{d}/trolley.wav', trolley, .5)
    sw = []
    n = int(.45 * SR); y = 0
    for i in range(n):
        lp = .05 + .6 * (i / n)
        y += lp * (random.uniform(-1, 1) - y)
        sw.append(y * math.sin(math.pi * i / n))
    write(f'{d}/swish.wav', sw, .6)
    water = mix((noise(1.2, 3, .3), 0), *[(sweep(random.uniform(500, 900), random.uniform(1200, 1800), .06, .03), random.uniform(0, 1.1)) for _ in range(14)])
    write(f'{d}/water.wav', water, .5)
    write(f'{d}/fluff.wav', noise(.4, .15, .04), .6)
    hum = []
    for i in range(int(2.0 * SR)):
        t = i / SR
        hum.append(.6 * math.sin(2 * math.pi * 70 * t) + .3 * math.sin(2 * math.pi * 140 * t) * (0.5 + 0.5 * math.sin(2 * math.pi * 1.5 * t)) + .15 * random.uniform(-1, 1) * (0.5 + 0.5 * math.sin(2 * math.pi * 0.75 * t)))
    write(f'{d}/washer.wav', hum, .45)
    write(f'{d}/clink.wav', mix((tone(2600, .35, .08, [(1, 1), (1.5, .6), (2.3, .3)]), 0), (tone(3100, .3, .06), .05)), .6)
    write(f'{d}/splash.wav', mix((noise(.7, .2, .5), 0), *[(sweep(random.uniform(800, 1400), random.uniform(300, 600), .08, .04), random.uniform(.05, .4)) for _ in range(8)]), .6)
    write(f'{d}/chirp.wav', mix((sweep(700, 1300, .14, .1), 0), (sweep(900, 1600, .16, .1), .14)), .7)
    write(f'{d}/coin.wav', mix((tone(1568, .12, .08, [(1, 1), (3, .2)]), 0), (tone(2093, .5, .2, [(1, 1), (3, .2)]), .08)), .6)
    notes = [523.25, 659.25, 783.99, 1046.5]
    write(f'{d}/success.wav', mix(*[(tone(f, .9, .35, [(1, 1), (2, .3), (3, .1)]), k * .12) for k, f in enumerate(notes)]), .7)
    write(f'{d}/boop.wav', mix((tone(330, .25, .1, [(1, 1), (2, .1)]), 0), (tone(262, .3, .12), .12)), .5)
    write(f'{d}/pop.wav', sweep(400, 900, .08, .03), .6)
    write(f'{d}/sparkle.wav', mix(*[(tone(random.choice([2093, 2349, 2637, 3136]), .4, .12), k * .05) for k in range(7)]), .5)
    write(f'{d}/hammer.wav', mix(*[(mix((noise(.1, .03, .5), 0), (tone(180, .12, .05), 0)), k * .25) for k in range(3)]), .6)
    # gentle music-box loop (C major pentatonic, 16 bars @ 96 bpm, 2 beats/bar)
    beat = 60 / 96
    melody = [72, 76, 79, 76, 74, 72, 74, 76, 79, 81, 79, 76, 74, 76, 72, -1,
              69, 72, 74, 76, 74, 72, 69, 67, 69, 72, 76, 74, 72, 69, 72, -1]
    bass = [48, 55, 52, 55, 45, 52, 48, 55]
    tracks = []
    for k, m in enumerate(melody):
        if m < 0: continue
        f = 440 * 2 ** ((m - 69) / 12)
        tracks.append((tone(f, beat * 2.2, .7, [(1, 1), (2, .25), (4.1, .08)], .003), k * beat))
    for k, m in enumerate(bass):
        for j in range(2):
            f = 440 * 2 ** ((m - 69) / 12)
            tracks.append(([.45 * s for s in tone(f, beat * 2, .9, [(1, 1), (2, .15)], .01)], (k * 4 + j * 2) * beat))
    loop = mix(*tracks)
    total = int(len(melody) * beat * SR)
    tail = loop[total:]
    loop = loop[:total]
    for i, s in enumerate(tail[:total]):
        loop[i] += s
    write(f'{d}/music_loop.wav', loop, .35)

if __name__ == '__main__':
    main(sys.argv[1])
