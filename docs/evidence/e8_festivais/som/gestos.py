"""Rebuild original foley for the post office. Run with Python, NumPy and SciPy.

Each model below is a material and a motion. Times are local to the actual
contact on the corresponding game animation. All output is mono PCM.
"""
import argparse
import json
from pathlib import Path

import numpy as np
from scipy import signal
from scipy.io import wavfile

RATE = 32000
SEED = 28711


class Take:
    def __init__(self, seed):
        self.rng = np.random.default_rng(SEED + seed)
        self.t = np.arange(int(RATE * 1.7)) / RATE
        self.x = np.zeros_like(self.t)

    def place(self, at, voice):
        i = int(round(at * RATE))
        self.x[i:i+len(voice)] += voice

    def band(self, n, low, high):
        sos = signal.butter(2, (low, high), fs=RATE, btype="bandpass", output="sos")
        noise = signal.sosfilt(sos, self.rng.normal(size=n))
        return noise / max(0.04, np.std(noise))

    def modes(self, at, freqs, decays, amplitudes, level, stretch=1):
        """The decay times are the e-folding times of a struck body."""
        n = int(min(len(self.t)-at*RATE-1, 6.8 * max(decays) * RATE))
        t = self.t[:n]
        voice = sum(a*np.exp(-t/d)*np.sin(2*np.pi*f*stretch*t)
                    for a, f, d in zip(amplitudes, freqs, decays))
        self.place(at, level*voice*(1-np.exp(-t/.00055)))

    def click(self, at, level, low=1500, high=7700, length=.003):
        t = self.t[:int(7*length*RATE)]
        voice = self.band(len(t), low, high) * np.exp(-t/length)
        self.place(at, level * voice * (1-np.exp(-t/.00045)))

    def rub(self, at, duration, level, material, grain=1, reverse=False):
        """Friction darkens and roughens as a hand slows toward an edge."""
        n = int(RATE*duration)
        u = np.linspace(0., 1., n)
        press = np.sin(np.pi * u**.69)**1.03
        v = 1-u if reverse else u
        bands = {
            'paper': (350, 1850, 1600, 8500, .40),
            'pen': (850, 2750, 2800, 7250, .55),
            'wood': (110, 750, 820, 2850, .31),
            'cloth': (190, 940, 950, 3800, .58),
            'sugar': (900, 2400, 2900, 9050, .6),
        }
        lo, hi, lo2, hi2, balance = bands[material]
        texture = self.band(n, lo, hi) * (balance + v*.40)
        texture += self.band(n, lo2, hi2) * (1.0-balance + .29*(1-v))
        # Non-periodic bursts of pressure around the teeth of the paper.
        speed = 39 if material == 'paper' else 86
        bumps = np.interp(u, np.linspace(0, 1, max(4, int(duration*speed))),
                          self.rng.uniform(.28, 1.28, max(4, int(duration*speed))))
        texture *= (1-grain) + grain*bumps
        self.place(at, level * texture * press)

    def bend(self, at, level, scale=1):
        # A bowed sheet snaps back flat. Its high bands decay first.
        self.click(at, level*.36, 610, 6400, .005)
        self.modes(at, (344, 529, 939, 1794), (.011,.014,.011,.006),
                   (.49,.73,.42,.32), level, scale)

    def board(self, at, level, scale=1):
        self.click(at, level*.22, 710, 6400, .0038)
        self.modes(at, (160, 322, 491, 836, 1405, 2790),
                   (.027,.018,.024,.017,.006,.005),
                   (.81,.51,.32,.51,.43,.18), level, scale)

    def ceramic(self, at, level, scale=1, rim=False):
        # A cup full of coffee. Two close bowl modes beat against each other.
        if rim:
            freqs, amounts = (862,876,1834,2847,4130,5481), (.37,.21,.88,.39,.19,.11)
            times = (.054,.038,.089,.052,.023,.012)
        else:
            freqs, amounts = (535,548,1177,1669,2584,3570), (.70,.49,.63,.34,.19,.11)
            times = (.047,.056,.074,.045,.029,.017)
        self.modes(at, freqs, times, amounts, level, scale)
        self.click(at, level*.24, 1290, 7250, .002)

    def coin(self, at, level, scale=1):
        self.click(at, level*.23)
        self.modes(at, (971, 1652, 2771, 3543), (.019,.051,.041,.017),
                   (.25,.59,1,.17), level, scale)

    def print(self, target, duration, peak, warmth):
        """Round off the first sharp transient, then set the mix level."""
        x = self.x[:round(duration*RATE)].copy()
        x = signal.sosfilt(signal.butter(1, 59, fs=RATE, btype="high", output="sos"), x)
        x = signal.sosfilt(signal.butter(2, 9700, fs=RATE, output="sos"), x)
        x = np.tanh(warmth * x / np.max(np.abs(x)))
        x[:12] *= np.linspace(0,1,12)
        x[-480:] *= np.linspace(1,0,480)**2
        x *= 10**(peak/20)/np.max(np.abs(x))
        pcm = np.rint(x*32767).astype('<i2')
        wavfile.write(target, RATE, pcm)
        return {
            "duration_ms": round(duration*1000),
            "peak_db": peak,
            "rms_db": round(20*np.log10(np.sqrt(np.mean(x*x))),2),
            "onset_ms": round(1000*np.argmax(np.abs(x) > .01*max(abs(x)))/RATE, 2)
        }


def flip(a, v):
    """Leaf lifted from a stack, small fold, palm smoothing it flat."""
    s = (.96, 1.13, .87)[v]
    a.bend(.001, .35, s*1.12)
    a.rub(.001, .085*s, .31, 'paper')
    a.bend(.036*s, .19, s*1.3)
    a.rub(.053*s, .103*s, .24, 'paper', .77, True)
    a.bend(.103*s, .24, s)
    return .170*s+.012, -13.4, 1.45


def slide(a, v):
    s = (1., .86)[v]
    a.rub(.0, .091*s, .36, 'paper', .7)
    a.board(.067*s, .39, 1.31/s)
    a.bend(.080*s, .18, .75/s)
    a.rub(.076*s, .086, .19, 'paper', .85)
    return .172, -12.2, 1.4


def returned(a, v):
    s = (1.,1.11)[v]
    a.board(.0, .31, .94/s)
    a.bend(.009, .56, 1.1/s)
    a.rub(.039, .116*s, .29, 'paper', 1, True)
    a.bend(.125*s, .22, .97)
    a.rub(.16*s, .084*s, .15, 'cloth')
    return .26*s, -13.2, 1.35


def stamp(a, _):
    a.board(.0, 1.0, .84)
    a.click(.002, .29, 290, 2100, .011)
    a.bend(.009, .14, 1)
    a.rub(.079, .044, .12, 'paper')
    a.bend(.121, .23, .72)
    a.rub(.112, .062, .15, 'paper')
    return .21, -9.4, 1.86


def writing(a, v):
    s = (1.0, .91)[v]
    for at,d,level in [(0,.074,.51),(.068,.039,.31),(.09,.119,.48),(.222,.051,.36),(.261,.073,.29)]:
        a.rub(at*s, d*s, level, 'pen', .83)
    a.click(.379*s, .42, 1200, 6100, .004)
    a.bend(.380*s, .16, 1.6)
    return .425*s, -15.4, 1.42


def send(a, _):
    a.bend(.0,.48,1.15)
    a.rub(.0,.122,.32,'paper')
    a.bend(.102,.34,.89)
    a.rub(.178,.136,.3,'paper')
    a.board(.271,.41,.93)
    a.rub(.273,.119,.20,'paper')
    a.board(.375,.27,.74)
    return .485,-12.2,1.44


def drawer(a, _):
    a.bend(.001,.45,.81)
    a.rub(.001,.11,.28,'paper')
    a.rub(.12,.252,.32,'wood', .57)
    a.modes(.139, (254,497), (.069,.037), (.65,.42), .14)
    a.board(.342,.78,.74)
    a.board(.369,.16,1.38)
    return .483,-11.0,1.63


def cups(a, _):
    a.board(.0,.63,.84)
    a.ceramic(.002,.57,.92)
    a.rub(.032,.075,.13,'wood')
    a.board(.281,.47,.91)
    a.ceramic(.283,.81,1.18)
    a.ceramic(.304,.17,1.18)
    return .61,-12.1,1.33


def spoon(a, v):
    for i in range(1+v):
        t = .320*i
        a.rub(t,.083,.17,'sugar',.91)
        a.ceramic(t+.043,.63-.08*i,1-.048*i,True)
        a.ceramic(t+.074,.084,.995-i*.04,True)
    return .365+.32*v,-14.7,1.09


def purchase(a, _):
    # Open the leather purse and place a coin on the wooden counter.
    a.rub(.0,.088,.31,'cloth')
    a.board(.086,.49,1.23)
    a.coin(.087,.51,.91)
    a.coin(.138,.20,1.12)
    a.coin(.163,.086,1.04)
    a.rub(.183,.075,.18,'paper')
    return .304,-12.1,1.38


def receive(a, _):
    # Turn the thick card once, slip it into the album, press the cover.
    a.bend(.0,.58,1.18)
    a.rub(.005,.085,.28,'paper')
    a.rub(.122,.168,.42,'paper',.82)
    a.board(.266,.48,.78)
    a.rub(.262,.093,.14,'cloth')
    return .382,-12.3,1.35


CASES = [
    ('paper', flip, 3), ('slide', slide, 2), ('return', returned, 2),
    ('stamp', stamp, 1), ('write', writing, 2), ('letter', send, 1),
    ('drawer', drawer, 1), ('cups', cups, 1), ('spoon',spoon,1),
    ('two_spoons', lambda a,_: spoon(a,1), 1),
    ('purchase',purchase,1), ('receive',receive,1),
]


def main(folder, report):
    folder.mkdir(exist_ok=True, parents=True)
    stats = {}
    for i, (key, model, count) in enumerate(CASES):
        for v in range(count):
            a = Take(i*29+v)
            name = "post_"+key + ("_"+str(v+1) if v > 0 else "")
            stats[name] = a.print(folder/(name+".wav"), *model(a,v))
    report.write_text(json.dumps(stats, indent=2)+"\n",encoding="utf-8")


if __name__ == "__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument('folder',type=Path)
    ap.add_argument('report',type=Path)
    args=ap.parse_args()
    main(args.folder,args.report)
