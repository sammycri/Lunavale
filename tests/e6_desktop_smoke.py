"""OS-input smoke for the exported Lunavale desktop binary.

The game renders the proof frames through its own Movie Maker option. The data
folders and Save5 fixtures are private to this run. There are no game hooks.
"""

import argparse
from array import array
import hashlib
import json
import os
from pathlib import Path
import platform
import shutil
import time
import wave

if os.name == "nt":
    from e6_desktop_window import Window
else:
    from e6_desktop_x11 import Window

APP_DIRECTORY = "Lunavale — Raízes do Amanhã"


def writing_profile(profile):
    profile.mkdir(exist_ok=True)
    if os.name == "nt":
        environment = {"APPDATA": str(profile), "LOCALAPPDATA": str(profile)}
        app = profile / "Godot"
    else:
        environment = {"XDG_DATA_HOME": str(profile / "data"),
                       "XDG_CONFIG_HOME": str(profile / "config"), "XDG_CACHE_HOME": str(profile / "cache")}
        app = profile / "data" / "godot"
    return os.environ | environment, app / "app_userdata" / APP_DIRECTORY / "campaign"


def read_state(save):
    try:
        return json.loads(save.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return {}


def wait_for(predicate, description, seconds=15):
    end = time.monotonic() + seconds
    while time.monotonic() < end:
        value = predicate()
        if value:
            return value
        time.sleep(0.05)
    raise RuntimeError(description)


def audio_report(path):
    with wave.open(str(path)) as audio:
        width = audio.getsampwidth()
        frames = audio.getnframes()
        peak = 0
        while data := audio.readframes(16384):
            samples = array({2: "h", 4: "i"}[width])
            samples.frombytes(data)
            peak = max(peak, max(map(abs, samples), default=0))
        return {"channels": audio.getnchannels(), "sample_rate": audio.getframerate(),
                "frames": frames, "peak_pcm": peak}


class Session:
    def __init__(self, executable, profile, evidence, name, resolution=(960, 540)):
        self.evidence = evidence
        self.name = name
        self.raw = evidence / ("raw-" + name)
        self.raw.mkdir()
        environment, folder = writing_profile(profile)
        self.save = folder / "state.json"
        self.preferences = folder / "preferences.cfg"
        self.log = evidence / (name + ".log")
        width, height = resolution
        options = [
            "--resolution", f"{width}x{height}", "--position", "32,32",
            "--log-file", str(self.log), "--max-fps", "60",
            "--write-movie", str(self.raw / "frame.png"), "--fixed-fps", "30",
        ]
        self.window = Window(executable, options, environment)

    def __enter__(self):
        return self

    def __exit__(self, *_):
        self.window.close()

    def frame(self, label=None, count=6):
        before = len(list(self.raw.glob("frame*.png")))

        def ready():
            frames = sorted(self.raw.glob("frame*.png"))
            return frames[-2] if len(frames) >= before + count else None

        output = wait_for(ready, f"O jogo parou de produzir quadros em {self.name}.",
                          seconds=max(15.0, count / 5.0))
        if label:
            shutil.copyfile(output, self.evidence / (label + ".png"))
            print(f"{label}: {self.window.size()}", flush=True)

    def key(self, key, seconds=0.12):
        self.window.key_state(key, True)
        try:
            time.sleep(seconds)
        finally:
            self.window.key_state(key, False)

    def click(self, x, y):
        width, height = self.window.size()
        self.window.click(round(x * width / 960), round(y * height / 540))

    def save_from_pause(self):
        before = self.save.stat().st_mtime_ns if self.save.is_file() else 0
        self.key("Escape")
        self.frame(count=4)
        self.key("Down")
        self.key("Down")
        self.key("Return")
        wait_for(lambda: self.save.is_file() and self.save.stat().st_mtime_ns > before,
                 "O botão Salvar não atualizou o slot isolado.")

    def walk_to_mine(self):
        self.window.key_state("w", True)
        try:
            return wait_for(lambda: mine_state(self.save), "O caminho físico não entrou na Aurora.", 12)
        finally:
            self.window.key_state("w", False)


def mine_state(save):
    state = read_state(save)
    return state if state.get("region") == "mine" and state.get("flags", {}).get("current_floor") == 1 else None


def launch_fresh(executable, output):
    profile = output / "perfil-fazenda"
    with Session(executable, profile, output, "fazenda") as app:
        app.frame("01-titulo")
        app.key("Return")
        app.frame("02-prologo")
        app.key("Return")
        app.frame("03-fazenda")
        app.save_from_pause()
        app.frame("04-salvar")
        state = read_state(app.save)
        if state.get("region") != "farm" or state.get("version") != 5:
            raise RuntimeError("A partida nova não gravou o Save5 esperado na fazenda.")
    return audio_report(output / "raw-fazenda" / "frame.wav")


def stage_save(profile, fixture):
    _, folder = writing_profile(profile)
    folder.mkdir(parents=True)
    shutil.copyfile(fixture, folder / "state.json")


def play_aurora(executable, fixture, output):
    profile = output / "perfil-aurora"
    stage_save(profile, fixture)
    with Session(executable, profile, output, "aurora-entrada") as app:
        app.frame("05-continuar-pedra-clara")
        app.key("Return")
        app.frame("06-trilhos")
        entered = app.walk_to_mine()
        app.frame("07-mina-piso-1")
        app.key("4")
        app.frame(count=4)
        app.click(524, 292)
        app.frame("08-picareta", count=3)
        app.frame(count=12)
        app.save_from_pause()
        app.frame("09-salvamento-no-piso")
        saved = app.save.read_bytes()
    with Session(executable, profile, output, "aurora-retorno") as app:
        app.frame("10-continuar-piso-1")
        if app.save.read_bytes() != saved:
            raise RuntimeError("Iniciar o processo substituiu o slot anterior sem comando.")
        app.key("Return")
        app.frame("11-piso-restaurado")
        app.window.key_state("w", True)
        try:
            app.frame(count=100)
        finally:
            app.window.key_state("w", False)
        app.frame("12-confirmacao-da-escadaria")
        app.key("Down")
        app.key("Return")
        state = wait_for(lambda: read_state(app.save).get("flags", {}).get("e2_aurora_returned", False),
                         "O retorno confirmado pela escadaria não produziu o checkpoint de superfície.")
        returned = read_state(app.save)
        if not state or returned["region"] != "stone":
            raise RuntimeError("Depois do retorno, o Save5 precisa registrar Pedra Clara.")
        app.frame("13-retorno-pedra-clara")
    return {"entrada": entered["player_pos"], "piso": entered["flags"]["current_floor"],
            "retorno": returned["player_pos"], "regiao_final": returned["region"],
            "audio_mina": audio_report(output / "raw-aurora-retorno" / "frame.wav")}


def play_bento(executable, fixture, output):
    profile = output / "perfil-ferraria"
    stage_save(profile, fixture)
    with Session(executable, profile, output, "ferraria") as app:
        app.frame()
        app.key("Return")
        app.frame("14-ferraria-rotina")
        app.frame("15-ferraria-martelada", count=165)
        app.key("e")
        app.frame("16-retrato-bento")


def check_display(executable, output):
    profile = output / "perfil-opcoes"
    with Session(executable, profile, output, "opcoes") as app:
        app.frame()
        windowed = app.window.size()
        app.click(678, 250)
        app.frame("17-opcoes-via-ponteiro")
        app.click(453, 329)
        app.frame("18-resolucoes")
        app.click(205, 307 if os.name == "nt" else 387)
        wait_for(lambda: app.preferences.is_file() and b"Vector2i(640, 360)" in app.preferences.read_bytes(),
                 "A resolução 640 × 360 não persistiu após escolhida pelo menu.")
        app.frame("19-resolucao-selecionada")
        selected = app.window.size()
        app.click(439, 267)
        wait_for(lambda: b"fullscreen=true" in app.preferences.read_bytes(),
                 "O controle Tela cheia não persistiu o modo ativo.")
        app.frame("20-tela-cheia")
        fullscreen = app.window.size()
        if fullscreen[0] <= selected[0] or fullscreen[1] <= selected[1]:
            raise RuntimeError("O gerenciador de janelas não aplicou Tela cheia.")
        app.click(439, 267)
        wait_for(lambda: b"fullscreen=false" in app.preferences.read_bytes(),
                 "O controle Tela cheia não retornou ao modo janela.")
        app.frame()
        restored = app.window.size()
        if restored != selected:
            raise RuntimeError("O tamanho selecionado não voltou ao sair da tela cheia.")
    profile = output / "perfil-proporcao"
    with Session(executable, profile, output, "proporcao", resolution=(1024, 768)) as app:
        app.frame("21-titulo-4x3")
        original = app.window.size()
        app.window.resize(1140, 720)
        app.frame("22-redimensionamento-nativo")
        resized = app.window.size()
        if resized == original:
            raise RuntimeError("O redimensionamento nativo não mudou o tamanho da janela.")
    spacious = output / "perfil-16x10"
    with Session(executable, spacious, output, "janela-16x10", resolution=(1280, 800)) as app:
        app.frame("23-titulo-16x10")
        wide = app.window.size()
        if wide != (1280, 800):
            raise RuntimeError("A janela 16:10 não respeitou a resolução solicitada.")
    return {"janela": windowed, "resolucao_menu": selected, "tela_cheia": fullscreen,
            "janela_restaurada": restored,
            "proporcao_alternativa": original, "redimensionamento": resized, "proporcao_16x10": wide}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("binary", type=Path)
    parser.add_argument("fixtures", type=Path)
    parser.add_argument("evidence", type=Path)
    options = parser.parse_args()
    original = options.binary.resolve(strict=True)
    fixtures = options.fixtures.resolve(strict=True)
    output = options.evidence.resolve()
    output.mkdir(parents=True)
    executable = output / original.name
    shutil.copyfile(original, executable)
    executable.chmod(0o700)
    with executable.open("rb") as artifact:
        sha = hashlib.file_digest(artifact, "sha256").hexdigest()
    print(f"Pacote sob teste {executable} · sha256 {sha}", flush=True)
    report = {"artifact": original.name, "sha256": sha, "platform": platform.platform(),
              "archive_bytes": executable.stat().st_size}
    report["audio_fazenda"] = launch_fresh(executable, output)
    report["dungeon"] = play_aurora(executable, fixtures / "aurora.json", output)
    play_bento(executable, fixtures / "bento.json", output)
    report["janela"] = check_display(executable, output)
    if not report["audio_fazenda"]["peak_pcm"] or not report["dungeon"]["audio_mina"]["peak_pcm"]:
        raise RuntimeError("A captura de áudio do pacote está silenciosa.")
    errors = {}
    for logfile in output.glob("*.log"):
        suspicious = [line for line in logfile.read_text(encoding="utf-8").splitlines()
                      if line.startswith(("ERROR:", "SCRIPT ERROR:", "WARNING:"))]
        if suspicious:
            errors[logfile.name] = suspicious
    report["avisos_e_erros"] = errors
    (output / "resultado.json").write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n",
                                           encoding="utf-8")
    print(f"Fluxos do pacote concluídos no SO. Conferir telas e logs em {output}.", flush=True)


if __name__ == "__main__":
    main()
