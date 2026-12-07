"""Render the campaign's original layered material sounds."""

import dataclasses
import hashlib
import json
from pathlib import Path
import wave

import numpy as np
from scipy.signal import butter, sosfilt

ROOT = Path(__file__).resolve().parents[4]
OUT = ROOT / "assets/audio/gameplay"
RATE = 44_100


@dataclasses.dataclass(frozen=True)
class NoiseLayer:
    at: float
    duration: float
    low: float
    high: float
    gain: float
    attack: float
    decay: float


@dataclasses.dataclass(frozen=True)
class ToneLayer:
    at: float
    duration: float
    frequency: float
    bend: float
    gain: float
    attack: float
    decay: float = 4.1


def texture(at, duration, lo, hi, gain, attack=.005, decay=4.8):
    return NoiseLayer(at, duration, lo, hi, gain, attack, decay)


def tone(at, duration, hz, gain, bend=-.03, attack=.003):
    return ToneLayer(at, duration, hz, bend, gain, attack)


def fragments(at, end, count, lo, hi, gain, duration=.039):
    return [texture(float(t), duration * (.82 + i % 3 * .13), lo, hi,
                    gain * (1. - .55 * i / count), .004, 5.2)
            for i, t in enumerate(np.linspace(at, end, count))]


def body(at, duration, modes, gain, bend=-.04):
    return [tone(at + i * .0015, duration * (.89 ** i), hz, gain / (1.65 ** i), bend)
            for i, hz in enumerate(modes)]


def steps():
    return {
        "foot_grass": [texture(0, .09, 151, 1170, .31), texture(.012, .090, 1120, 5210, .51, .017),
                       *fragments(.014, .081, 4, 780, 6430, .18), tone(0,.064,110,.18,-.30)],
        "foot_earth": [texture(0,.105,91,788,.60), texture(.020,.09,780,2630,.29,.013),
                       *fragments(.004,.059,4,260,3320,.19), tone(0,.074,128,.23,-.41)],
        "foot_stone": [texture(0,.064,650,5530,.53), *fragments(.008,.063,3,1100,4850,.24),
                       *body(0,.074,[225,813,1325],.34)],
        "foot_wood": [texture(0,.094,134,1770,.38), texture(.013,.078,900,3640,.31),
                      *body(0,.126,[145,299,517,1519],.63), tone(.018,.083,702,.067,.31,.014)],
    }


def rocks():
    ores = {
        "stone": ([489,1088,1690,2487], 311, 4212, .103),
        "copper": ([598,1139,2024,3036], 441, 5220, .176),
        "iron": ([355,979,2601,3991], 240, 5760, .126),
        "crystal": ([1047,1563,1853,3132], 630, 5830, .231),
    }
    bank = {}
    for ore, (modes, lo, hi, ring) in ores.items():
        contact = [texture(0,.074,160,1043,.30), texture(0,.067,lo,hi,.53),
                   *body(.003,ring,modes,.54 if ore != "stone" else .42)]
        bank["mine_strike_"+ore] = contact + [texture(.028,.066,720,3650,.11,.012)]
        bank["mine_break_"+ore] = contact + [
            texture(.012,.237,145,1560,.71,.008), *fragments(.015,.205,9,lo*.72,hi,.36),
            *body(.126,.161,[hz*.83 for hz in modes],.25)]
    return bank


def field():
    return {
        "field_till": [texture(0,.115,130,980,.77), texture(.035,.152,870,3675,.54,.016),
                       *fragments(.057,.119,5,410,3340,.21), tone(0,.089,127,.24,-.43)],
        "field_untill": [texture(0,.124,370,2740,.57,.025), texture(.069,.08,90,820,.54),
                         *fragments(.073,.132,4,360,2210,.21)],
        "field_seed": [*fragments(.005,.105,6,916,5680,.50), tone(.007,.055,413,.21,-.32)],
        "field_water": [texture(.005,.240,660,3500,.50,.028), texture(.033,.300,1500,5810,.48,.029,3.4),
                        *fragments(.049,.218,7,880,4450,.25,.044), tone(.106,.097,530,.076,.68,.016)],
        "field_harvest": [texture(0,.103,620,5540,.62,.010), texture(.048,.134,190,1260,.50),
                          *fragments(.051,.119,4,960,4980,.29), *body(.049,.154,[208,417,600],.27)],
        "field_supply": [texture(0,.178,680,4030,.61,.035), *fragments(.035,.15,6,293,4400,.40)],
        "eat": [*fragments(.021,.141,3,590,3980,.54,.065), texture(.108,.103,200,1050,.22,.024)],
        "wood_strike": [texture(0,.084,630,4920,.66), texture(.018,.125,160,1510,.36),
                        *body(0,.132,[143,364,729,1180],.60)],
        "wood_fall": [texture(0,.390,165,3489,.62,.043,3.8), texture(.076,.251,69,490,.87),
                      *body(.083,.295,[73,158,269,532],.62), *fragments(.099,.247,6,453,4630,.33)],
        "pick_item": [texture(.004,.082,420,2470,.43,.006), *body(.028,.114,[326,633,1401],.57)],
        "pick_coins": [*body(0,.164,[655,1660,2320],.60), *body(.063,.149,[783,1855,3135],.43)],
        "leather_clasp": [texture(0,.104,267,3224,.45,.018), *body(.091,.111,[552,1158,2551],.53)],
        "page_turn": [texture(0,.151,648,3700,.44,.028), *fragments(.028,.143,6,1318,6700,.37,.027)],
        "door_wood": [texture(0,.172,136,1411,.38,.029), tone(.028,.162,262,.26,.22,.019),
                      *body(.13,.172,[154,393,644,1028],.58)],
        "item_set": [texture(0,.076,273,3159,.38), *body(.018,.106,[210,501,1690],.54)],
        "storage": [texture(0,.120,299,2600,.51,.021), *body(.063,.133,[170,346,836],.52)],
        "trade_buy": [texture(0,.135,750,3750,.41,.012), *body(.049,.176,[523,1330,2667],.47),
                      *body(.093,.147,[659,1472,3061],.41)],
        "trade_sell": [*body(0,.165,[610,1837,2663],.44), texture(.052,.099,640,4190,.42),
                       *body(.104,.153,[403,1162,2211],.35)],
    }


def combat():
    return {
        "dash_slide": [texture(0,.169,246,2950,.64,.026), texture(.022,.145,111,960,.43,.017)],
        "blade_air": [texture(0,.164,340,2600,.64,.040), texture(.029,.091,2350,4910,.30,.028),
                      tone(.039,.081,1132,.070,-.49,.023)],
        "blade_hit": [texture(0,.104,98,718,.73), texture(.006,.071,714,2471,.51),
                      *body(.003,.153,[139,223,554,1340],.48)],
        "blade_block": [texture(0,.068,1230,5770,.53),
                        *body(.001,.267,[610,976,1627,3640,3910],.67)],
        "foe_fall": [texture(0,.214,135,1040,.53,.007), *fragments(.048,.174,7,356,3601,.35),
                     *body(.019,.182,[95,292,709],.38)],
        "hero_hurt": [texture(0,.103,113,750,.75), tone(.019,.182,143,.41,-.37)],
        "foe_ready": [texture(0,.186,295,644,.46,.032,3.9),
                      tone(.017,.200,277,.26,.36,.028), tone(.102,.111,367,.29,.28,.011)],
        "guardian_ready": [texture(0,.258,93,482,.41,.031,3.7),
                           tone(.012,.285,171,.48,.40,.032), tone(.131,.202,260,.33,.41,.018),
                           tone(.199,.093,419,.15,.20,.010)],
        "foe_dig": [texture(0,.114,111,951,.53), *fragments(.037,.172,7,161,2520,.62),
                    *body(.020,.148,[118,297,511],.45)],
        "foe_spit": [texture(0,.094,379,3772,.59,.014), tone(.021,.183,716,.39,-.54),
                     *fragments(.070,.141,4,1272,6133,.32)],
        "hazard_slate_warn": [*fragments(0,.146,5,211,4302,.42), tone(.041,.231,281,.32,.43,.016)],
        "hazard_slate_burst": [texture(0,.258,103,1640,.79), *fragments(.011,.217,6,1356,6631,.57),
                              *body(.003,.229,[115,251,421,1130],.54)],
        "hazard_spark_warn": [texture(.003,.235,630,2552,.56,.013,3.9),
                              tone(.012,.238,447,.38,.39,.009), tone(.125,.177,462,.25,.45,.006)],
        "hazard_spark_burst": [*fragments(0,.137,5,350,6930,.69), tone(.011,.185,314,.34,-.68)],
        "hazard_root_warn": [texture(0,.233,197,833,.33,.036,3.8),
                             tone(.018,.261,146,.56,.29,.061), tone(.060,.216,297,.31,.12,.030)],
        "hazard_root_burst": [texture(0,.274,90,1022,.65,.008), tone(.004,.238,89,.42,-.32),
                              *fragments(.064,.238,6,230,2265,.34)],
    }


def fishing():
    return {
        "fishing_line": [texture(0,.178,491,2470,.56,.026), texture(.042,.093,2220,3912,.41,.023)],
        "fishing_float": [texture(0,.090,627,3820,.53), tone(.004,.111,414,.49,-.62),
                          tone(.028,.103,503,.15,.19,.012)],
        "fishing_small": [tone(.002,.077,631,.56,-.32), texture(.003,.077,934,2949,.22,.007)],
        "fishing_hook": [texture(0,.125,260,3020,.64), tone(.001,.144,384,.61,-.62),
                         tone(.059,.178,716,.44,.008,.007), tone(.112,.114,968,.33,-.019)],
        "fishing_reel": [texture(0,.189,615,2590,.29,.029), *fragments(0,.145,9,1210,5920,.53),
                         *body(.114,.101,[289,618,877],.24)],
        "fishing_escape": [texture(0,.165,470,3250,.48,.008), tone(.015,.146,420,.40,-.38),
                          texture(.076,.198,855,4860,.44,.012)],
        "fishing_success": [texture(0,.170,430,5310,.51,.009), tone(.009,.122,465,.36,-.44),
                            *body(.074,.185,[587,1234,2255],.44),
                            *body(.145,.247,[880,1857,3276],.36)],
        "net_swing": [texture(0,.143,640,2800,.43,.025), texture(.025,.122,1417,5326,.54,.032)],
        "net_catch": [texture(0,.145,640,5832,.52,.009), *body(.051,.153,[432,860,1429],.46),
                      tone(.120,.170,642,.28,.11,.013)],
    }


PRIORITIES = {
    "fishing_hook": 3, "foe_ready": 3, "guardian_ready": 3, "hero_hurt": 3,
    "hazard_slate_warn": 3, "hazard_spark_warn": 3, "hazard_root_warn": 3,
    "hazard_slate_burst": 2, "hazard_spark_burst": 2, "hazard_root_burst": 2,
    "fishing_success": 2, "blade_block": 2, "blade_hit": 2, "net_catch": 2,
    "trade_buy": 2, "trade_sell": 2, "wood_fall": 2, "foe_fall": 2,
}
COOLDOWNS = {
    "foe_ready": .13, "guardian_ready": .13, "pick_item": .075, "pick_coins": .075,
    "blade_block": .055, "blade_hit": .055, "foe_fall": .070,
}


def limits(key):
    if key.startswith("foot_"):
        return 4, .27, 0
    if key == "fishing_small":
        return 2, .28, 1
    if key.startswith("mine_break_"):
        return 3, .60, 2
    if key.startswith("mine_strike_") or key in ("field_till", "wood_strike"):
        return 3, .47, 1
    if PRIORITIES.get(key, 1) == 3:
        return 2, .58, 3
    if key in ("storage", "trade_buy", "trade_sell", "pick_item", "pick_coins"):
        return 3, .39, PRIORITIES.get(key, 1)
    return 3, .52 if PRIORITIES.get(key, 1) == 2 else .43, PRIORITIES.get(key, 1)


def render(parts, rng, peak):
    end = max(part.at + part.duration for part in parts)
    sound = np.zeros(int((end + .055) * RATE))
    base_tone = rng.uniform(.971, 1.029)
    for part in parts:
        count = round(part.duration * RATE)
        time = np.arange(count) / RATE
        at = round(max(0., part.at + rng.uniform(-.002, .002)) * RATE)
        envelope = np.minimum(1., time / part.attack)
        envelope *= .5 + .5 * np.cos(np.pi * np.clip((time / part.duration - .70) / .30, 0., 1.))
        envelope *= np.exp(-part.decay * time / part.duration)
        if isinstance(part, NoiseLayer):
            scale = rng.uniform(.93, 1.07)
            filt = butter(2, (part.low * scale, part.high * scale), fs=RATE,
                          btype="bandpass", output="sos")
            sample = sosfilt(filt, rng.normal(0., 1., count))
            sample /= max(float(np.std(sample)) * 3.1, .03)
        else:
            hz = part.frequency * base_tone * rng.uniform(.989, 1.011)
            phase = 2 * np.pi * hz * time * (1. + part.bend * time / (2. * part.duration))
            sample = np.sin(phase + rng.uniform(-.15, .15))
        sound[at:at+count] += sample * envelope * part.gain * rng.uniform(.92, 1.08)
    sound = sosfilt(butter(2, 62, btype="highpass", fs=RATE, output="sos"), sound)
    sound = np.tanh(sound * 1.4)
    sound *= peak / max(float(np.max(np.abs(sound))), .001)
    sound[-661:] *= np.linspace(1., 0., 661)
    return (sound * 32767).astype("<i2")


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    index = {}
    for key, score in (steps() | field() | rocks() | combat() | fishing()).items():
        variants, peak, group = limits(key)
        index[key] = {"priority": group, "cooldown": COOLDOWNS.get(key, 0.), "takes": []}
        for take in range(variants):
            seed = int.from_bytes(hashlib.sha256(f"lunavale-e10/{key}/{take}".encode()).digest()[:8], "big")
            samples = render(score, np.random.default_rng(seed), peak)
            path = OUT / f"{key}_{take+1:02}.wav"
            with wave.open(str(path), "wb") as file:
                file.setparams((1, 2, RATE, len(samples), "NONE", "not compressed"))
                file.writeframes(samples.tobytes())
            index[key]["takes"].append(
                {"file": path.name, "sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
                 "samples": len(samples), "peak": round(float(np.max(np.abs(samples))) / 32767, 4),
                 "rms": round(float(np.sqrt(np.mean((samples.astype(float) / 32767) ** 2))), 4)})
    Path(__file__).with_name("tomadas.json").write_text(
        json.dumps(index, indent=2, ensure_ascii=False) + "\n", encoding="utf8", newline="\n")
    print(f"{len(index)} effects with {sum(len(q['takes']) for q in index.values())} distinct WAV files")


if __name__ == "__main__":
    main()
