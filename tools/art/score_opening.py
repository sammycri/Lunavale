"""Partitura original do prólogo. Recriar: python tools/art/score_opening.py"""
from pathlib import Path
import numpy as np
from scipy import signal
import subprocess
import re
import tempfile

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets/audio/opening"
SR = 32000
edit = (ROOT / "scripts/intro_film.gd").read_text(encoding="utf-8")
CUES = {}
LENGTH = 0.0
for cue, seconds in re.findall(r'\{"cue":"(\w+)","plate":"\w+","seconds":([\d.]+)', edit):
    CUES[cue] = LENGTH
    LENGTH += float(seconds)
rng = np.random.default_rng(3719)
music = np.zeros((round(SR * LENGTH), 2), dtype=np.float32)
room = np.zeros_like(music)


def add(stem, at, wave, pan=0.5):
    offset = round(at * SR)
    n = min(len(wave), len(stem) - offset)
    if n <= 0:
        return
    gain = np.array([np.cos(pan * np.pi / 2), np.sin(pan * np.pi / 2)])
    stem[offset:offset + n] += wave[:n, None] * gain[None, :]


def t_for(seconds):
    return np.arange(round(seconds * SR)) / SR


def note(start, midi, velocity=0.16, length=4.2, pan=0.47, voice="felt"):
    t = t_for(length)
    freq = 440 * 2 ** ((midi - 69) / 12)
    base = 2 * np.pi * freq * t
    if voice == "bow":
        vibrato = 0.06 * np.sin(2 * np.pi * 4.6 * t)
        wave = np.sin(base + vibrato) + 0.20 * np.sin(2 * base + vibrato) + 0.10 * np.sin(3 * base)
        env = np.minimum(t / 0.8, 1.0) * np.minimum((length - t) / 0.9, 1.0)
        wave *= env * (0.88 + 0.12 * np.sin(2 * np.pi * 0.65 * t))
    else:
        wave = np.zeros_like(t)
        partials = [(1.0, 1.0, 0.9), (2.002, 0.38, 1.5), (3.012, 0.19, 2.3), (4.03, 0.07, 3.8)]
        if voice == "strings":
            partials = [(1.0,.93,.69),(2.0,.34,1.1),(3.001,.27,1.7),(4.004,.16,2.6),(6.01,.09,5)]
            wave += .055 * np.sin(2*np.pi*freq*t*1.008) * np.exp(-t*1.4)
        if voice == "glass":
            partials = [(1, 0.77, 0.9), (2.71, 0.32, 2.1), (4.02, 0.12, 2.8)]
        for ratio, amp, damping in partials:
            wave += amp * np.sin(base * ratio) * np.exp(-t * damping)
        wave *= (1 - np.exp(-t * 96)) * np.minimum((length - t) / 0.2, 1)
    y = velocity * wave
    add(music, start, y, pan)
    # A pair of early reflections situates the notes without obscuring the rests.
    add(music, start + 0.058, y * 0.12, 1 - pan)
    add(music, start + 0.143, y * 0.07, 0.66)


def hiss(seconds, low, high):
    sos = signal.butter(2, [low, high], btype="bandpass", fs=SR, output="sos")
    band = signal.sosfilt(sos, rng.standard_normal(round(seconds * SR)))
    return band / max(0.1, np.std(band))


def birds(at, pan):
    for delay, pitch in [(0, 1930), (0.23, 2350)]:
        t = t_for(0.16)
        freq = pitch + 410 * np.sin(np.pi * t / 0.16)
        add(room, at + delay, 0.029 * np.sin(2 * np.pi * np.cumsum(freq) / SR) * np.sin(np.pi * t / 0.16)**2, pan)


def breeze(start, length, gain, pan, low, high):
    t = t_for(length)
    env = np.minimum(t/1.1, 1.0) * np.minimum((length-t)/1.3, 1.0)
    env *= 0.63 + 0.22 * np.sin(t*0.85 + 1.3) + 0.12 * np.sin(t*1.4)
    add(room, start, hiss(length, low, high) * env * gain, pan)


def click(at, freq, gain=0.035, pan=0.5):
    t = t_for(0.095)
    body = np.sin(2*np.pi*freq*t) * np.exp(-t*90)
    transient = hiss(0.095, 650, 3600) * np.exp(-t*160)
    add(room, at, gain*(body+0.65*transient), pan)


# Each musical or physical gesture is anchored to the edit rather than wall time.
# Plucked fourths belong to the father. The machine shortens them to a strict
# ostinato; both hands return to a freely spaced phrase outside the farm.
def phrase(cue, notes, voice="felt", pan=.48):
    for after, pitch, velocity, length in notes:
        note(CUES[cue]+after, pitch, velocity, length, pan, voice)


def harmony(cue, notes):
    for after, pitch, length, velocity, pan in notes:
        note(CUES[cue]+after, pitch, velocity, length, pan, "bow")


phrase("table", [(1.0,62,.13,3.7),(2.77,69,.11,3.9),(4.01,71,.13,3.4),(5.87,66,.093,3.5)])
phrase("space", [(.28,50,.13,4.5),(1.88,57,.08,3.4),(4.52,62,.14,3.5),(6.34,69,.11,4.2)],"strings")
phrase("jump", [(.64,67,.12,4),(2.16,71,.08,3.3),(3.51,74,.13,3.2),(4.36,76,.08,2.6),(6.11,74,.15,4.5)])
harmony("jump", [(0.2,43,7.7,.047,.38),(1.1,59,6.3,.034,.64)])
phrase("sunday", [(.70,66,.092,4.1),(2.32,69,.11,3.1),(4.06,64,.095,4.3),(5.49,62,.085,3.2)],"strings")
harmony("sunday", [(.1,45,6.6,.064,.36),(.38,57,5.2,.035,.61)])
harmony("curtain", [(0,42,6.9,.071,.39),(.54,61,6,.043,.60)])
phrase("curtain", [(.36,69,.14,3.3),(1.27,73,.13,2.9),(2.58,76,.13,3.3),(3.59,78,.16,3.3),(5.43,81,.11,3.1)])
harmony("call", [(.09,47,6.9,.058,.39),(.49,62,5.8,.033,.62)])
phrase("call", [(.55,71,.11,2.4),(1.51,74,.12,2.6),(3.41,78,.11,3.5),(5.08,76,.11,2.7)])
# The timing quantizes as the presentation runs unattended. No bass resolution.
for idx, key in enumerate([57,64,66,61,57,64,66,61,57,64,66,61]):
    note(CUES["demo"]+.24+idx*.55, key, .088-idx*.0025, 1.65, .38 if idx%2==0 else .64,"glass")
harmony("demo", [(.0,42,7.6,.056,.34)])
phrase("client", [(.60,69,.085,3.3),(2.51,66,.076,3.1),(5.20,61,.070,4.1)],pan=.41)
harmony("client", [(.65,42,6.6,.043,.63)])
phrase("chair", [(1.2,62,.077,3.8),(4.05,57,.052,3.1)])
# Leave unscored air from the empty chair through the badge hitting cardboard.
phrase("badge", [(5.72,50,.070,4.6)],"strings")
phrase("key", [(1.43,62,.105,4.2),(3.51,69,.099,3.6),(5.02,71,.09,3.8)],"strings")
harmony("glass", [(.19,43,8.6,.061,.33),(.69,59,7.5,.046,.65)])
phrase("glass", [(.77,66,.125,4.1),(2.62,69,.105,4.0),(4.05,74,.134,4.2),(6.73,73,.099,3.8)])
harmony("boards", [(.13,45,7.6,.060,.35),(.35,57,6.2,.037,.68)])
phrase("boards", [(.55,64,.096,3.2),(1.74,69,.11,4.0),(3.48,71,.118,4.1),(5.80,66,.094,3.4)],"strings")
harmony("gate", [(.18,43,6.8,.054,.35),(.76,62,6.4,.036,.64)])
phrase("gate", [(.80,67,.101,4),(2.55,71,.099,3.2),(4.19,74,.116,4.2),(5.92,69,.082,3.6)])
phrase("threshold", [(.29,50,.12,5.5),(.87,57,.087,4.7),(2.03,62,.115,4.5),(3.57,69,.102,4.5),(4.68,71,.105,3.7),(6.24,66,.084,2.65)],"strings")
harmony("threshold", [(.0,38,8.1,.066,.35),(1.5,57,6.2,.037,.66)])

# The home motif migrates from hand-plucked strings to keys as he starts writing.
phrase("cables",[(.66,57,.093,3.4),(2.35,62,.086,3.0),(4.05,64,.072,3.1)],"strings")
phrase("outside",[(.55,67,.102,3.5),(2.14,71,.103,3.2),(3.41,74,.09,3.6),(6.10,69,.084,3.0)],"strings")
harmony("outside",[(.48,43,6.9,.047,.36)])
phrase("wonder",[(.51,64,.093,3.2),(1.98,66,.092,3.7),(4.56,69,.105,3.3)])
phrase("stranger",[(.96,60,.098,3.0),(2.23,64,.095,3.5),(4.27,67,.11,3.2),(6.15,69,.09,3.1)],"strings")
harmony("stranger",[(.31,41,7.2,.045,.56)])
phrase("world",[(.39,71,.102,3.3),(2.04,74,.11,3.6),(4.65,76,.092,2.2)])
# Let the modem perform the cue itself: the score returns only once the line connects.
phrase("dial",[(8.15,62,.083,3.0),(9.25,69,.073,3.4)],"strings")
phrase("learning",[(.54,66,.118,2.9),(1.69,69,.10,3.0),(3.10,71,.116,3.4),(4.66,74,.117,3.5),(6.00,69,.10,3.5)])
harmony("learning",[(.13,43,7.6,.052,.35),(.77,59,6.5,.03,.66)])
phrase("notebooks",[(.58,62,.106,3.1),(2.12,66,.102,3.0),(3.64,69,.091,2.8)],"strings")
# Leave the empty space before the first note, then quote the father's opening
# phrase in the lower register without its closing answer.
phrase("portrait",[(2.35,50,.085,4.5),(4.24,57,.076,4.2),(5.73,59,.055,3.1)],"strings")
phrase("redundant",[(1.3,54,.059,4.1),(4.42,49,.043,2.4)])
phrase("neighbor",[(1.28,55,.082,3.9),(3.58,62,.087,3.5),(5.43,66,.074,3.1)],"strings")


def tap(cue, after, freq, gain=.035, pan=.5):
    click(CUES[cue]+after, freq, gain, pan)


def rustle(cue, after, duration, low, high, gain, pan):
    t=t_for(duration)
    envelope=np.sin(np.pi*t/duration)**1.3 * (.62+.25*np.sin(t*13)+.13*np.cos(t*26))
    add(room,CUES[cue]+after,hiss(duration,low,high)*envelope*gain,pan)


def chirp(cue, after, hz0, hz1, length, gain, pan):
    t=t_for(length)
    phase=2*np.pi*(hz0*t+.5*(hz1-hz0)*t*t/length)
    wave=(np.sin(phase)+.25*np.sin(2*phase))*np.sin(np.pi*t/length)**1.6
    add(room,CUES[cue]+after,gain*wave,pan)


def steps(cue, offsets, floor):
    for idx, after in enumerate(offsets):
        pan=.43+.13*(idx%2)
        tap(cue,after,96 if floor=="wood" else 68,.055,pan)
        rustle(cue,after+.015,.18,120,1300 if floor=="wood" else 2300,.055,pan)
        if floor=="wood":
            chirp(cue,after+.045,330,260,.125,.023,pan)


# An acoustic memory of a dial-up modem. Mechanical plug, steady line tone,
# dual-tone number, ringback, answer carrier and a band-limited data handshake.
def line_tone(after, duration, hz, gain, pan=.53):
    t = t_for(duration)
    attack = np.minimum(t/.013,1) * np.minimum((duration-t)/.017,1)
    wave = sum(np.sin(2*np.pi*p*t) for p in hz)/len(hz)
    add(room,CUES["dial"]+after, gain*attack*wave,pan)

rustle("cables",1.1,.72,190,1850,.035,.44)
tap("cables",2.14,340,.052,.41)
rustle("cables",3.8,.55,165,1500,.031,.59)
tap("cables",5.06,228,.051,.59)
breeze(CUES["outside"],14.8,.013,.66,140,1650)
for after,pan in [(1.16,.72),(4.60,.27),(8.45,.64),(12.43,.32)]:
    birds(CUES["outside"]+after,pan)
# Chalked hopscotch outside the open door. The light heels land at the
# same four times as the two runs of the painted child in the courtyard.
for after, level in [(2.15,.050),(3.05,.056),(9.25,.045),(10.15,.048)]:
    tap("outside",after,119,level,.27)
    rustle("outside",after+.014,.115,190,1250,level*.46,.27)
breeze(CUES["stranger"],14.6,.011,.35,130,1550)
steps("stranger",[.54,1.17,1.83],"gravel")
# Pencil touches the back of the envelope, joins the two icons and lifts.
tap("world",1.20,760,.022,.57)
rustle("world",1.25,.61,970,3150,.014,.57)
rustle("world",1.94,.77,820,3200,.016,.58)
rustle("world",3.35,.18,340,1270,.012,.54)
tap("dial",.43,260,.045,.31)
rustle("dial",.69,.46,270,2200,.032,.51)
tap("dial",1.20,595,.075,.55)
line_tone(1.40,.67,[421],.055)
digits=[(770,1336),(697,1477),(852,1209),(770,1477),(697,1336),(941,1336),(852,1336)]
for index,pair in enumerate(digits):
    line_tone(2.15+index*.23,.14,pair,.075)
line_tone(3.99,.47,[405,458],.055)
line_tone(5.00,.62,[1950],.056)
for i in range(12):
    line_tone(5.64+i*.065,.062,[1220,1810] if i%3 else [1650,2090],.048)
t=t_for(1.33)
data=(np.sign(np.sin(t*2*np.pi*19))*np.sin(2*np.pi*1450*t)+.47*np.sin(2*np.pi*1940*t))
grain=hiss(1.33,680,2650)
envelope=np.minimum(t/.085,1)*np.minimum((1.33-t)/.18,1)
add(room,CUES["dial"]+6.45,(data*.023+grain*.023)*envelope,.53)
tap("dial",7.89,370,.030,.56)
breeze(CUES["learning"],7.85,.005,.66,130,1250)
rustle("learning",.69,.70,370,1840,.026,.45)
chirp("learning",5.79,506,509,.13,.028,.55)
chirp("learning",5.98,648,651,.20,.024,.56)
rustle("notebooks",.76,.61,490,2460,.038,.43)
rustle("notebooks",3.65,.87,470,2450,.025,.56)
breeze(CUES["portrait"]+.25,8.2,.005,.60,120,720)
rustle("portrait",1.06,.57,350,1450,.030,.43)
tap("portrait",1.78,155,.027,.45)

breeze(.15,29.6,.007,.48,90,660)
birds(.73,.18)
tap("table",2.28,135,.052,.40)
chirp("table",3.03,420,575,.29,.043,.64)
for after in [1.3,1.52,2.5,5.13]:
    tap("space",after,640,.045,.5)
chirp("space",3.65,590,265,.22,.038,.57)
tap("jump",1.2,580,.055,.46)
for i, freq in enumerate([615,770,922]):
    chirp("jump",3.3+i*.095,freq,freq*1.012,.125,.035,.58)
breeze(CUES["sunday"],7.2,.018,.54,68,470)
rustle("sunday",2.66,1.13,100,980,.046,.31)
breeze(CUES["curtain"],21.4,.013,.54,130,1200)
for after,pan in [(2.90,.20),(3.83,.74),(5.1,.31),(5.70,.77)]:
    tap("curtain",after,1200,.048,pan)
for after in [1.0,1.52,2.29]:
    chirp("call",after,196,195,.23,.046,.68)
# Scattered handclaps decay in the auditorium. A packed crowd is not a loop.
for i in range(91):
    at=CUES["curtain"]+2.6+rng.uniform(0,5.8)
    t=t_for(.11)
    y=.03*hiss(.11,550,2900)*np.exp(-t*50)
    pan=rng.uniform(.10,.89)
    add(room,at,y,pan)
    add(room,at+.085,y*.32,1-pan)
for i in range(8):
    tap("demo",.59+i*.72,740,.027,.60)
breeze(CUES["client"]+.06,16.85,.011,.64,620,2400)
breeze(CUES["chair"],8.2,.009,.39,52,290)
rustle("chair",.69,.58,85,630,.031,.46)
# Cardboard, the badge on the desk and the fold of a box, with space between.
rustle("badge",1.09,1.05,145,1390,.064,.41)
tap("badge",3.05,370,.069,.64)
tap("badge",3.10,236,.029,.61)
rustle("badge",4.09,.57,190,1560,.059,.50)
rustle("badge",4.97,.63,170,900,.042,.37)
chirp("neighbor",.46,482,559,.11,.037,.48)
breeze(CUES["key"]+.8,6.9,.004,.58,75,410)
breeze(CUES["glass"]-.28,9.4,.025,.37,50,410)
for i,after in enumerate(np.arange(.27,8.8,.52)):
    tap("glass",after,64,.037 if i%2 else .023,.38+i*.009)
breeze(CUES["boards"]-.22,15.6,.018,.59,242,1770)
steps("boards",[.55,1.22,1.93,2.66,3.39,4.09,4.81,5.50,6.23],"wood")
chirp("boards",3.47,476,303,.30,.045,.56)
birds(CUES["boards"]+6.1,.24)
steps("gate",[1.04,1.76,2.53,5.32,6.07],"gravel")
breeze(CUES["threshold"]-.69,9.2,.014,.33,130,1210)
birds(CUES["gate"]+3.65,.69)
birds(CUES["threshold"]+.45,.25)
tap("threshold",4.16,1660,.043,.50)
chirp("threshold",4.17,2105,2010,.12,.017,.52)
rustle("threshold",5.12,.66,180,1450,.019,.42)

OUT.mkdir(parents=True, exist_ok=True)
for stem, name, limit in [(music,"tema_do_regresso",0.71), (room,"sons_do_regresso",0.30)]:
    end = round(1.3*SR)
    stem[-end:] *= np.linspace(1,0,end)[:, None]
    peak = np.max(np.abs(stem))
    stem *= min(1.0, limit / max(peak, 0.0001))
    target = OUT / f"{name}.ogg"
    data = subprocess.run([
        "ffmpeg", "-loglevel", "error", "-f", "f32le", "-ar", str(SR), "-ac", "2",
        "-i", "pipe:0", "-fflags", "+bitexact", "-flags:a", "+bitexact",
        "-c:a", "libvorbis", "-q:a", "4", "-f", "ogg", "pipe:1",
    ], input=stem.astype("<f4").tobytes(), stdout=subprocess.PIPE, check=True).stdout
    if not target.exists() or target.read_bytes() != data:
        with tempfile.NamedTemporaryFile(dir=OUT, suffix=".tmp", delete=False) as pending:
            pending.write(data)
        candidate = Path(pending.name)
        try:
            candidate.replace(target)
        finally:
            candidate.unlink(missing_ok=True)
    print(name,len(stem)/SR,round(float(np.max(np.abs(stem))),3))

