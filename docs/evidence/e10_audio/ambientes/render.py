"""Render Lunavale's original room tones, weather and material gestures.

All notes and noises are generated here from deterministic envelopes, filters
and oscillator banks. FFmpeg encodes the result. No recording is downloaded.
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile

import numpy as np
from scipy import signal
import soundfile as sf

ROOT = Path(__file__).resolve().parents[4]
RATE = 32_000
DESTINATION = ROOT / "assets/audio/valley_rooms"

# Duration, tone bands, lane motion, and the material of sparse events.
BEDS = {
    "farm":          (26, (140, 640),  (670, 1240), 3, "grass", .010),
    "square":        (24, (165, 450),  (580, 1220), 2, "cloth", .009),
    "wood":          (29, (190, 680),  (930, 2390), 4, "leaves", .016),
    "lake":          (27, (113, 470),  (328, 830),  3, None, .008),
    "marsh":         (28, (186, 415),  (530, 930),  2, "reeds", .012),
    "ridge":         (24, (114, 238),  (390, 1080), 5, "grit", .009),
    "grove":         (29, (237, 540),  (760, 1770), 4, "cloth", .013),
    "house":         (28, (100, 280),  (340, 750),  2, "wood", .005),
    "workroom":      (26, (116, 370),  (430, 850),  2, "wood", .007),
    "stone_room":    (25, (83, 280),   (360, 520),  2, None, .006),
    "depth_aurora":  (29, (72, 280),   (320, 530),  3, "grit", .012),
    "depth_copper":  (25, (113, 262),  (630, 970),  2, "grit", .011),
    "depth_cistern": (28, (85, 174),   (255, 570),  2, "drip", .011),
    "depth_roots":   (27, (68, 208),   (290, 510),  3, "wood", .009),
}
WEATHER = ("rain_ground", "rain_roof", "wind_trees", "wind_window")
LOCAL = ("water_shore", "water_reeds", "water_well", "water_chamber", "hearth")
WILD = ("duck_1", "duck_2", "squirrel_1", "squirrel_2", "hare_1", "hare_2")


def rng_for(key: str):
    return np.random.default_rng(int.from_bytes(hashlib.sha256(key.encode()).digest()[:8], "little"))


def band(generator, frames: int, low: float, high: float) -> np.ndarray:
    """Filter a cyclic buffer, with real neighboring samples at both ends."""
    pulse = generator.standard_normal(frames)
    pad = min(RATE // 4, frames)
    wrapped = np.concatenate((pulse[-pad:], pulse, pulse[:pad]))
    response = signal.butter(2, [low, high], fs=RATE, btype="bandpass", output="sos")
    out = signal.sosfiltfilt(response, wrapped)[pad:pad+frames]
    return out / max(float(out.std()), 1e-8)


def air(generator, frames: int, low: float, high: float,
        portion: float = .29, drift: int = 3) -> np.ndarray:
    common = band(generator, frames, low, high)
    lateral = band(generator, frames, low, high)
    position = np.linspace(0., 2. * np.pi, frames, endpoint=False)
    swell = .72 + .16*np.sin(position*drift + .7) + .10*np.cos(position*(drift+1) - .6)
    side = portion*lateral*(.78+.22*np.cos(position*2+.3))
    return np.column_stack((common+side, common-side))*swell[:, None]


def add(target: np.ndarray, clip: np.ndarray, at: float, gain: float, width: float) -> None:
    begin = round(at*RATE) % len(target)
    placement = np.array([np.sqrt(1.-width), np.sqrt(1.+width)])
    samples = clip[:, None]*placement[None, :]*gain
    whole = min(len(clip), len(target)-begin)
    target[begin:begin+whole] += samples[:whole]
    if whole < len(clip):
        target[:len(clip)-whole] += samples[whole:]


def material(generator, kind: str, duration: float) -> np.ndarray:
    frames = max(12, round(duration*RATE))
    t = np.arange(frames)/RATE
    frac = t/duration
    warm_envelope = np.sin(np.pi*frac)**1.6
    if kind in ("grass", "leaves", "cloth", "reeds", "scurry"):
        lo,hi = {"grass":(870,2760),"leaves":(1200,3500),"cloth":(340,1280),
                 "reeds":(570,2100),"scurry":(390,1920)}[kind]
        motion = .73 + .27*np.sin(2.*np.pi*(5.+generator.uniform(-1.6,2.4))*frac)
        return .27*band(generator,frames,lo,hi)*motion*warm_envelope
    if kind in ("wood","grit","ember"):
        low,high,root = {"wood":(185,850,126),"grit":(530,2400,294),
                         "ember":(480,5400,169)}[kind]
        frequency = root*generator.uniform(.84,1.21)
        partials = np.sin(2.*np.pi*t*frequency) + .3*np.sin(2.*np.pi*t*frequency*2.14)
        noise = band(generator,frames,low,high)
        return (.17*partials+.25*noise)*(1.-np.exp(-t*400.))*np.exp(-frac*5.7)*warm_envelope
    if kind in ("drip","lap","water"):
        root = generator.uniform(153.,364.) if kind == "drip" else generator.uniform(76.,158.)
        resonance = np.sin(2.*np.pi*root*t*(1.+frac*.51))
        lapping = band(generator,frames,310 if kind=="drip" else 190,2300 if kind=="drip" else 1700)
        shape = warm_envelope*np.exp(-frac*(3. if kind=="drip" else .7))
        return (.12*resonance + .32*lapping)*shape
    if kind == "duck":
        pivot=generator.uniform(240.,290.)
        throat = sum(weight*np.sin(2.*np.pi*t*pivot*partial*(1.-.25*frac))
                     for partial, weight in ((1.,.65),(2.,.33),(3.,.23),(4.,.08)))
        return (.28*throat+.055*band(generator,frames,680,1700))*warm_envelope*np.exp(-frac*1.4)
    raise ValueError(kind)


def scatter(target, generator, kind, count, length, level, interval):
    times = np.linspace(0.0, len(target)/RATE, count, endpoint=False)
    for at in times:
        duration=generator.uniform(*interval)
        add(target,material(generator,kind,duration),
            (at+generator.uniform(0.01,.88)*(len(target)/RATE)/count) % length,
            level*generator.uniform(.60,1.30),generator.uniform(-.32,.32))


def landscape(key, generator):
    span, base, close, motion, gesture, level = BEDS[key]
    frames = span*RATE
    mix = air(generator,frames,*base,drift=motion)*.74
    mix += air(generator,frames,*close,portion=.41,drift=motion+1)*.26
    mix *= level
    if gesture:
        density = 18 if gesture in ("leaves","grass","reeds") else 10
        scatter(mix,generator,gesture,density,span,level*1.5,(.17,.47))
    return mix


def climate(key, generator):
    span = 31 if key.startswith("rain") else 30
    frames = span*RATE
    if key == "rain_ground":
        mix = .014*air(generator,frames,480,2300,portion=.54,drift=5)
        mix += .006*air(generator,frames,150,870,drift=3)
        scatter(mix,generator,"water",280,span,.021,(.036,.100))
        scatter(mix,generator,"drip",90,span,.030,(.025,.087))
    elif key == "rain_roof":
        mix = .010*air(generator,frames,160,795,portion=.19,drift=4)
        mix += .003*air(generator,frames,335,1270,drift=2)
        scatter(mix,generator,"wood",185,span,.017,(.018,.062))
    elif key == "wind_trees":
        mix = .018*air(generator,frames,120,710,portion=.41,drift=4)
        mix += .009*air(generator,frames,650,1750,drift=7)
        scatter(mix,generator,"leaves",52,span,.033,(.17,.68))
    else:
        mix = .011*air(generator,frames,100,390,portion=.16,drift=3)
        mix += .004*air(generator,frames,540,1040,drift=5)
        scatter(mix,generator,"cloth",11,span,.021,(.13,.49))
    return mix


def localized(key, generator):
    frames = 25*RATE
    if key == "hearth":
        mix = .012*air(generator,frames,106,425,drift=4)
        scatter(mix,generator,"ember",112,25,.075,(.018,.150))
    elif key in ("water_well","water_chamber"):
        thick = key == "water_well"
        mix = (.005 if thick else .010)*air(generator,frames,230,690,drift=4)
        scatter(mix,generator,"drip",30 if thick else 38,25,.12,(.10,.26))
        if not thick:
            delayed = mix.copy()
            mix += .19*np.roll(delayed, round(.171*RATE), axis=0)
            mix += .08*np.roll(delayed[:, ::-1], round(.261*RATE), axis=0)
    else:
        reeds = key == "water_reeds"
        mix = (.014 if reeds else .019)*air(generator,frames,250 if reeds else 160,760,drift=6)
        scatter(mix,generator,"lap",34 if reeds else 51,25,.080,(.26,.85))
        if reeds:
            scatter(mix,generator,"reeds",29,25,.024,(.15,.42))
    return mix


def wild(key, generator):
    mix = np.zeros((round(.65*RATE),2))
    pan = generator.uniform(-.13,.13)
    if key.startswith("duck"):
        add(mix,material(generator,"duck",.22),.014,.63,pan)
        add(mix,material(generator,"lap",.32),.09,.42,-pan)
    elif key.startswith("squirrel"):
        add(mix,material(generator,"scurry",.14),.008,.40,pan)
        add(mix,material(generator,"wood",.18),.13,.32,-pan)
        add(mix,material(generator,"leaves",.21),.17,.31,pan)
    else:
        add(mix,material(generator,"scurry",.18),.008,.37,pan)
        add(mix,material(generator,"grass",.27),.082,.29,-pan)
    return mix


def encode(mix, key, out, ffmpeg):
    # Blend across the wrap with the closest circular interpolation. The ramp
    # occupies four ms and avoids dropping every bed to digital silence.
    touch = round(RATE*.004)
    center = (mix[0]+mix[-1]) * .5
    ramp = np.sin(np.linspace(0.,np.pi*.5,touch))[:, None]**2
    mix[:touch] = mix[:touch]*ramp + center*(1.-ramp)
    mix[-touch:] = mix[-touch:]*ramp[::-1] + center*(1.-ramp[::-1])
    peak = max(float(np.max(np.abs(mix))), 1e-8)
    if peak > .32:
        mix = mix * (.32/peak)
    with tempfile.TemporaryDirectory() as work:
        path=Path(work)/"premix.wav"
        sf.write(path,mix,RATE,subtype="PCM_24")
        subprocess.run([ffmpeg,"-y","-nostdin","-loglevel","error","-i",str(path),"-c:a","libvorbis",
                        "-q:a","4","-map_metadata","-1","-metadata","title="+key,
                        str(out)],check=True)
    decoded, rate = sf.read(out)
    assert rate == RATE and decoded.shape == mix.shape, (key, rate, decoded.shape)
    boundary=float(np.max(np.abs(decoded[-1]-decoded[0])))
    # At the last sample/first sample boundary, the quiet blend should be
    # within the typical differences generated by the encoded texture itself.
    local=float(np.quantile(np.abs(np.diff(decoded,axis=0)),.98))
    return {"duration":len(decoded)/RATE,"channels":decoded.shape[1],"rate":rate,
            "peak_dbfs":round(20.*np.log10(np.max(np.abs(decoded))),2),
            "rms_dbfs":round(20.*np.log10(np.sqrt(np.mean(decoded**2))),2),
            "wrap_step":round(boundary,7),"typical_steps_p98":round(local,7),
            "sha256":hashlib.sha256(out.read_bytes()).hexdigest(),"bytes":out.stat().st_size}


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output",type=Path,default=DESTINATION)
    parser.add_argument("--manifest",type=Path,default=Path(__file__).with_name("origens.json"))
    parser.add_argument("--ffmpeg",default="ffmpeg")
    args=parser.parse_args()
    args.output.mkdir(parents=True,exist_ok=True)
    registry={**dict.fromkeys(BEDS,landscape),**dict.fromkeys(WEATHER,climate),
              **dict.fromkeys(LOCAL,localized),**dict.fromkeys(WILD,wild)}
    manifest={}
    for key, render in registry.items():
        out=args.output/(key+".ogg")
        entry=encode(render(key,rng_for(key)),key,out,args.ffmpeg)
        entry["loop"]=key not in WILD
        manifest[key]=entry
    args.manifest.write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+"\n",encoding="utf8")
    print(len(manifest),sum(v["bytes"] for v in manifest.values()),"bytes codificados")


if __name__=="__main__":
    main()
