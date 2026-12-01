import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { spawn } from "node:child_process";
import { createReadStream } from "node:fs";
import * as files from "node:fs/promises";
import http from "node:http";
import os from "node:os";
import path from "node:path";
import { setTimeout as delay } from "node:timers/promises";
import { parseArgs } from "node:util";

const { values } = parseArgs({
  options: {
    root: { type: "string", default: "builds/e6/web" },
    out: { type: "string" }, chrome: { type: "string" },
    scenario: { type: "string" }, fixture: { type: "string" },
    software: { type: "boolean", default: false },
    headful: { type: "boolean", default: false },
  },
});
assert.ok(!values.headful || process.env.LUNAVALE_WEB_PRIVATE_QA === "1",
  "Launch the visible browser on a private desktop using the Web QA launcher.");
const root = await files.realpath(values.root);
const executable = values.chrome ??
  path.join(process.env.ProgramFiles ?? "C:/Program Files", "Google/Chrome/Application/chrome.exe");
const plan = values.scenario ? JSON.parse(await files.readFile(values.scenario, "utf8")) : [
  { action: "screenshot", name: "title" },
  { action: "resize", width: 1280, height: 720 },
  { action: "screenshot", name: "title-wide" },
];
const output = values.out ? path.resolve(values.out) :
  await files.mkdtemp(path.join(os.tmpdir(), "lunavale-web-evidence-"));
if (values.out) await files.mkdir(output);
const profile = await files.mkdtemp(path.join(os.tmpdir(), "lunavale-web-profile-"));
const exported = new Set((await files.readdir(root, { withFileTypes: true }))
  .filter(file => file.isFile()).map(file => file.name));
assert.ok(exported.has("index.html"), "The package must include index.html.");
const mime = {
  ".html": "text/html; charset=utf-8", ".js": "text/javascript; charset=utf-8",
  ".wasm": "application/wasm", ".png": "image/png", ".pck": "application/octet-stream",
  ".json": "application/json",
};
const report = {
  profile, root, results: [], engineMessages: [], networkErrors: [], audio: [],
  audioNodeTypes: {}, artifactSha256: {}, artifactBytes: {},
};

const server = http.createServer(async (request, reply) => {
  const url = new URL(request.url, "http://127.0.0.1");
  if (url.pathname === "/__fixture") {
    reply.writeHead(200, { "Content-Type": mime[".html"] });
    reply.end("<!doctype html><title>Lunavale Web QA fixture</title>");
    return;
  }
  const name = url.pathname === "/" ? "index.html" : url.pathname.slice(1);
  if (!exported.has(name)) {
    reply.writeHead(404).end();
    return;
  }
  const file = path.join(root, name);
  const stat = await files.stat(file);
  reply.writeHead(200, { "Content-Type": mime[path.extname(name)] ?? mime[".pck"],
    "Content-Length": stat.size, "Cache-Control": "no-cache" });
  createReadStream(file).pipe(reply);
});

async function eventually(getValue, reason, timeout = 15000) {
  const deadline = performance.now() + timeout;
  while (performance.now() < deadline) {
    const value = await getValue();
    if (value) return value;
    await delay(150);
  }
  throw new Error(reason);
}

class Page {
  constructor(socket) {
    this.socket = socket;
    this.sequence = 0;
    this.pending = new Map();
    this.handlers = new Map();
    socket.addEventListener("message", ({ data }) => {
      const message = JSON.parse(data);
      if (message.id) {
        const operation = this.pending.get(message.id);
        if (!operation) return;
        this.pending.delete(message.id);
        clearTimeout(operation.timer);
        if (message.error) operation.reject(new Error(message.error.message));
        else operation.resolve(message.result);
      } else {
        for (const listener of this.handlers.get(message.method) ?? []) listener(message.params);
      }
    });
    socket.addEventListener("close", () => {
      for (const pending of this.pending.values()) {
        clearTimeout(pending.timer);
        pending.reject(new Error("The browser closed the DevTools connection."));
      }
      this.pending.clear();
    });
  }
  on(method, listener) {
    const listeners = this.handlers.get(method) ?? [];
    listeners.push(listener);
    this.handlers.set(method, listeners);
  }
  call(method, params = {}) {
    const id = ++this.sequence;
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => {
        this.pending.delete(id);
        reject(new Error("Browser command timed out: " + method));
      }, 30000);
      this.pending.set(id, { resolve, reject, timer });
      this.socket.send(JSON.stringify({ id, method, params }));
    });
  }
  async evaluate(expression) {
    const response = await this.call("Runtime.evaluate", { expression, awaitPromise: true, returnByValue: true });
    if (response.exceptionDetails) {
      throw new Error(response.exceptionDetails.exception?.description ?? response.exceptionDetails.text);
    }
    return response.result.value;
  }
}

function getGameState(databaseName, storageKey) {
  return new Promise((resolve, reject) => {
    const request = indexedDB.open(databaseName);
    request.onerror = () => reject(request.error);
    request.onsuccess = () => {
      const db = request.result;
      const transaction = db.transaction("FILE_DATA", "readonly");
      const entry = transaction.objectStore("FILE_DATA").get(storageKey);
      transaction.oncomplete = () => {
        db.close();
        const contents = entry.result?.contents;
        if (!contents) resolve(null);
        else resolve(JSON.parse(new TextDecoder().decode(contents)));
      };
      transaction.onerror = () => reject(transaction.error);
    };
  });
}

async function findGameSave() {
  for (const description of await indexedDB.databases()) {
    if (!description.name?.startsWith("/userfs")) continue;
    const info = await new Promise((resolve, reject) => {
      const open = indexedDB.open(description.name);
      open.onerror = () => reject(open.error);
      open.onsuccess = () => {
        const db = open.result;
        if (!db.objectStoreNames.contains("FILE_DATA")) {
          db.close();
          resolve(null);
          return;
        }
        const transaction = db.transaction("FILE_DATA", "readonly");
        const keys = transaction.objectStore("FILE_DATA").getAllKeys();
        transaction.onerror = () => reject(transaction.error);
        transaction.oncomplete = () => {
          const storageKey = keys.result.find(key => typeof key === "string" &&
            /\/(?:state\.json|lunavale_v1\.json)$/.test(key));
          db.close();
          resolve(storageKey ? { db: description.name, key: storageKey } : null);
        };
      };
    });
    if (info) return info;
  }
  return null;
}

function seedGameSave(databaseName, storageKey, bytes) {
  return new Promise((resolve, reject) => {
    const request = indexedDB.open(databaseName);
    request.onerror = () => reject(request.error);
    request.onsuccess = () => {
      const db = request.result;
      const transaction = db.transaction("FILE_DATA", "readwrite");
      const store = transaction.objectStore("FILE_DATA");
      const current = store.get(storageKey);
      current.onsuccess = () => {
        const record = current.result;
        if (!record?.contents) {
          transaction.abort();
          reject(new Error("Expected bootstrap save is missing."));
          return;
        }
        store.put({ ...record, contents: new Uint8Array(bytes), timestamp: new Date() }, storageKey);
      };
      transaction.onerror = transaction.onabort = () => reject(transaction.error ?? new Error("Fixture transaction aborted"));
      transaction.oncomplete = () => { db.close(); resolve(true); };
    };
  });
}

const embed = (fn, ...args) => "(" + fn.toString() + ")(" + args.map(value => JSON.stringify(value)).join(",") + ")";
const summarize = save => ({
  version: save.version, region: save.region, day: save.day, chapter: save.quest_index,
  position: save.player_pos, floor: save.flags.current_floor, money: save.money,
  expedition: Boolean(save.flags.endless_run), minutes: save.minutes,
  toolMask: save.flags.e2_tool_mask ?? 0,
  auroraEntered: Boolean(save.flags.e2_aurora_entered),
  auroraReturned: Boolean(save.flags.e2_aurora_returned),
  receipts: Object.keys(save.reward_receipts ?? {}).sort(),
});
let child;
let page;
let storage;
let previousSave;
let targetOrigin;
const contextIds = new Set();

async function boot() {
  const start = performance.now();
  const requestedAt = Date.now();
  await page.call("Page.bringToFront");
  if (values.headful) await page.call("Emulation.setFocusEmulationEnabled", { enabled: true });
  await page.call("Page.navigate", { url: targetOrigin + "/index.html" });
  await eventually(() => page.evaluate(`(() => {
    const status = document.getElementById("status");
    return performance.timeOrigin >= ${requestedAt - 100} && document.readyState === "complete" &&
      document.getElementById("canvas")?.width > 0 && (!status || getComputedStyle(status).display === "none");
  })()`),
    "The Godot loading overlay never cleared.", 100000);
  await delay(350);
  report.results.push({ action: "boot", elapsedMs: Math.round(performance.now() - start) });
}

async function capture(name) {
  assert.match(name, /^[a-zA-Z0-9_-]+$/);
  const { data } = await page.call("Page.captureScreenshot", { format: "png", fromSurface: true });
  await files.writeFile(path.join(output, name + ".png"), Buffer.from(data, "base64"));
}

async function resize(width, height, scale = 1) {
  assert.ok(width >= 480 && width <= 2000 && height >= 250 && height <= 1400);
  await page.call("Emulation.setDeviceMetricsOverride", { width, height, deviceScaleFactor: scale, mobile: false });
  await delay(300);
  const layout = await page.evaluate(`(() => {
    const canvas = document.querySelector("canvas");
    const bounds = canvas.getBoundingClientRect();
    return { w: window.innerWidth, h: window.innerHeight, x: bounds.x, y: bounds.y,
      canvasWidth: bounds.width, canvasHeight: bounds.height,
      pixelWidth: canvas.width, pixelHeight: canvas.height, scale: window.devicePixelRatio,
      scrollX: document.documentElement.scrollWidth, scrollY: document.documentElement.scrollHeight };
  })()`);
  assert.equal(layout.w, width);
  assert.equal(layout.h, height);
  assert.equal(layout.canvasWidth, width);
  assert.equal(layout.canvasHeight, height);
  assert.equal(layout.scrollX, width);
  assert.equal(layout.scrollY, height);
  report.results.push({ action: "resize", layout });
}

async function keyboard(codes, milliseconds = 45, settle = 150) {
  const special = { Enter: [13, "Enter"], Escape: [27, "Escape"], Tab: [9, "Tab"],
    Space: [32, " "], ShiftLeft: [16, "Shift"], ArrowLeft: [37, "ArrowLeft"],
    ArrowUp: [38, "ArrowUp"], ArrowRight: [39, "ArrowRight"], ArrowDown: [40, "ArrowDown"] };
  for (const type of ["rawKeyDown", "keyUp"]) {
    if (type === "keyUp") await delay(milliseconds);
    for (const code of codes) {
      const character = code.match(/^(?:Key|Digit)([A-Z0-9])$/)?.[1];
      const [keyCode, key] = character ? [character.charCodeAt(0), character.toLowerCase()] : special[code] ?? [];
      assert.ok(keyCode, "Unsupported keyboard code " + code);
      await page.call("Input.dispatchKeyEvent", { type, code, key, windowsVirtualKeyCode: keyCode });
    }
  }
  await delay(settle);
}

async function click(x, y, hold = 0) {
  await page.call("Input.dispatchMouseEvent", { type: "mouseMoved", x, y });
  await page.call("Input.dispatchMouseEvent", { type: "mousePressed", x, y, button: "left", clickCount: 1 });
  if (hold) await delay(hold);
  await page.call("Input.dispatchMouseEvent", { type: "mouseReleased", x, y, button: "left", clickCount: 1 });
  await delay(300);
}

async function saveMatches(expected, moved, receipt) {
  storage ??= await page.evaluate(embed(findGameSave));
  if (!storage) return false;
  const save = await page.evaluate(embed(getGameState, storage.db, storage.key));
  if (!save) return false;
  const snapshot = summarize(save);
  if (Object.entries(expected).some(([key, value]) => snapshot[key] !== value)) return false;
  if (receipt && snapshot.receipts.filter(id => id === receipt).length !== 1) return false;
  if (moved && previousSave &&
    Math.hypot(...snapshot.position.map((coordinate, index) => coordinate - previousSave.position[index])) < moved) return false;
  return snapshot;
}

async function playStep(step) {
  console.log("Web QA: " + step.action + (step.name ? " " + step.name : ""));
  switch (step.action) {
    case "resize": return resize(step.width, step.height, step.scale);
    case "click": return click(step.x, step.y, step.hold);
    case "key": return keyboard(Array.isArray(step.code) ? step.code : [step.code], step.ms, step.settle);
    case "delay": return delay(step.ms);
    case "screenshot": return capture(step.name);
    case "reload": return boot();
    case "save": {
      const save = await eventually(() => saveMatches(step.expect ?? {}, step.moved, step.receipt),
        "The persisted snapshot did not match " + JSON.stringify(step.expect ?? {}), step.timeout ?? 15000);
      previousSave = save;
      report.results.push({ action: "save", name: step.name, ...save });
      return;
    }
    case "fixture": {
      assert.ok(values.fixture && storage, "A bootstrap save and --fixture are required.");
      const bytes = await files.readFile(values.fixture);
      const save = JSON.parse(bytes.toString("utf8"));
      assert.equal(save.region, "stone");
      assert.equal(save.quest_index, 4);
      await page.call("Page.navigate", { url: targetOrigin + "/__fixture" });
      await eventually(() => page.evaluate('document.title === "Lunavale Web QA fixture"'), "Could not stop game before fixture import.");
      await page.evaluate(embed(seedGameSave, storage.db, storage.key, [...bytes]));
      previousSave = null;
      report.results.push({ action: "fixture", sha256: createHash("sha256").update(bytes).digest("hex") });
      return boot();
    }
    case "audio": {
      const readings = new Map();
      for (let sample = 0; sample < 2; sample += 1) {
        if (sample > 0) await delay(320);
        for (const contextId of contextIds) {
          const { realtimeData } = await page.call("WebAudio.getRealtimeData", { contextId }).catch(() => ({}));
          if (!realtimeData) continue;
          if (!readings.has(contextId)) readings.set(contextId, []);
          readings.get(contextId).push(realtimeData);
        }
      }
      const contexts = [...readings.values()];
      assert.ok(contexts.some(([before, after]) => after && after.currentTime - before.currentTime > 0.1),
        "The WebAudio clock must advance while the game is active after a user gesture.");
      report.results.push({ action: "audio", name: step.name, readings: contexts });
      return;
    }
    case "frames": {
      const intervals = await page.evaluate(`new Promise(resolve => {
        let previous = performance.now();
        const durations = [];
        function frame(now) {
          durations.push(now - previous);
          previous = now;
          if (durations.length === 120) resolve(durations.slice(1));
          else requestAnimationFrame(frame);
        }
        requestAnimationFrame(frame);
      })`);
      intervals.sort((a, b) => a - b);
      report.results.push({ action: "frames", name: step.name, samples: intervals.length,
        median: intervals[Math.floor(intervals.length / 2)], p95: intervals[Math.floor(intervals.length * 0.95)],
        max: intervals.at(-1) });
      return;
    }
    case "fullscreen": {
      const { windowId } = await page.call("Browser.getWindowForTarget");
      await page.call("Emulation.clearDeviceMetricsOverride");
      await page.call("Browser.setWindowBounds", { windowId, bounds: { windowState: "fullscreen" } });
      await eventually(async () => (await page.call("Browser.getWindowBounds", { windowId })).bounds.windowState === "fullscreen",
        "The browser window did not enter fullscreen.", 5000);
      await delay(400);
      const layout = await page.evaluate(`(() => {
        const rect = document.querySelector("canvas").getBoundingClientRect();
        return { width: innerWidth, height: innerHeight, devicePixelRatio, canvasWidth: rect.width, canvasHeight: rect.height };
      })()`);
      assert.equal(layout.canvasWidth, layout.width);
      assert.equal(layout.canvasHeight, layout.height);
      await capture(step.name);
      await page.call("Browser.setWindowBounds", { windowId, bounds: { windowState: "normal" } });
      await eventually(async () => (await page.call("Browser.getWindowBounds", { windowId })).bounds.windowState === "normal",
        "The browser window did not leave fullscreen.", 5000);
      report.results.push({ action: "fullscreen", layout });
      return;
    }
    case "app-fullscreen": {
      await page.call("Page.bringToFront");
      const canvasIsFullscreen = 'document.fullscreenElement === document.querySelector("canvas")';
      assert.equal(await page.evaluate(canvasIsFullscreen), !step.enabled, "The canvas must start in the opposite mode.");
      await page.evaluate(`(() => {
        window.fullscreenAuditController?.abort();
        const controller = new AbortController();
        const events = [];
        window.fullscreenAuditController = controller;
        window.fullscreenAudit = events;
        for (const type of ["mousedown", "mouseup", "fullscreenchange", "fullscreenerror"]) {
          document.addEventListener(type, event => events.push({
            type, trusted: event.isTrusted, activation: navigator.userActivation.isActive,
            focused: document.hasFocus(), timing: performance.now()
          }), { capture: true, once: true, signal: controller.signal });
        }
      })()`);
      await click(step.x, step.y);
      let reached = false;
      try {
        await eventually(() => page.evaluate(`(${canvasIsFullscreen}) === ${step.enabled} &&
          window.fullscreenAudit.some(event => event.type === "fullscreenchange" && event.trusted)`),
          "The game's fullscreen switch did not reach the expected DOM state.", 6000);
        reached = true;
      } finally {
        const events = await page.evaluate("window.fullscreenAudit");
        report.results.push({ action: "app-fullscreen", enabled: step.enabled, reached, events });
      }
      await capture(step.name);
      return;
    }
    default: throw new Error("Unknown scenario action " + step.action);
  }
}

async function digest(file) {
  const hash = createHash("sha256");
  for await (const chunk of createReadStream(file)) hash.update(chunk);
  return hash.digest("hex");
}

try {
  await new Promise((resolve, reject) => server.listen(0, "127.0.0.1", resolve).once("error", reject));
  targetOrigin = "http://127.0.0.1:" + server.address().port;
  report.origin = targetOrigin;
  child = spawn(executable, [...(values.headful ? [] : ["--headless"]),
    "--remote-debugging-port=0", "--remote-debugging-address=127.0.0.1",
    "--user-data-dir=" + profile, "--no-first-run", "--disable-background-networking", "--disable-extensions",
    "--window-size=960,540", ...(values.software ? ["--use-angle=swiftshader", "--enable-unsafe-swiftshader"] : []),
    "about:blank"], { windowsHide: !values.headful, stdio: ["ignore", "ignore", "pipe"] });
  let launchError;
  child.once("error", error => { launchError = error; });
  child.stderr.on("data", data => { report.browserStderr = ((report.browserStderr ?? "") + data).slice(-4000); });
  const devtools = await eventually(async () => {
    if (launchError) throw launchError;
    return files.readFile(path.join(profile, "DevToolsActivePort"), "utf8").catch(() => "");
  }, "The isolated browser did not expose a DevTools port.");
  const port = Number(devtools.split(/\r?\n/)[0]);
  const tabs = await (await fetch("http://127.0.0.1:" + port + "/json/list")).json();
  const socket = new WebSocket(tabs.find(tab => tab.type === "page").webSocketDebuggerUrl);
  await new Promise((resolve, reject) => {
    socket.addEventListener("open", resolve, { once: true });
    socket.addEventListener("error", reject, { once: true });
  });
  page = new Page(socket);
  report.browser = await page.call("Browser.getVersion");
  report.browserWindow = values.headful ? "private desktop" : "headless";
  report.forcedSoftware = values.software;
  page.on("Runtime.consoleAPICalled", event => {
    const message = event.args.map(value => value.value ?? value.description).join(" ");
    if (message) report.engineMessages.push({ level: event.type, message });
  });
  page.on("Runtime.exceptionThrown", ({ exceptionDetails }) => {
    report.engineMessages.push({ level: "exception", message: exceptionDetails.exception?.description ?? exceptionDetails.text });
  });
  page.on("Network.responseReceived", ({ response }) => {
    if (response.status >= 400 && !response.url.endsWith("/favicon.ico")) {
      report.networkErrors.push({ url: response.url, status: response.status });
    }
  });
  page.on("WebAudio.contextCreated", ({ context }) => { contextIds.add(context.contextId); report.audio.push(context); });
  page.on("WebAudio.contextChanged", ({ context }) => { report.audio.push(context); });
  page.on("WebAudio.contextWillBeDestroyed", ({ contextId }) => { contextIds.delete(contextId); });
  page.on("WebAudio.audioNodeCreated", ({ node }) => {
    report.audioNodeTypes[node.nodeType] = (report.audioNodeTypes[node.nodeType] ?? 0) + 1;
  });
  await Promise.all(["Page", "Runtime", "Network", "WebAudio"].map(domain => page.call(domain + ".enable")));
  await page.call("Emulation.setDeviceMetricsOverride", { width: 960, height: 540, deviceScaleFactor: 1, mobile: false });
  for (const name of ["index.html", "index.js", "index.pck", "index.wasm"]) {
    const artifact = path.join(root, name);
    report.artifactBytes[name] = (await files.stat(artifact)).size;
    report.artifactSha256[name] = await digest(artifact);
  }
  await boot();
  for (const step of plan) await playStep(step);
  for (const [name, sha256] of Object.entries(report.artifactSha256)) {
    assert.equal(await digest(path.join(root, name)), sha256, "Package changed during the run: " + name);
  }
  report.passed = report.networkErrors.length === 0 &&
    !report.engineMessages.some(entry => entry.level === "exception" || entry.level === "error");
  if (!report.passed) process.exitCode = 1;
} catch (error) {
  report.passed = false;
  report.failure = String(error.stack ?? error);
  console.error(report.failure);
  if (page) await capture("failure").catch(() => {});
  process.exitCode = 1;
} finally {
  if (page) await Promise.race([page.call("Browser.close").catch(() => {}), delay(1500)]);
  page?.socket.close();
  child?.kill();
  server.closeAllConnections();
  server.close();
  await files.writeFile(path.join(output, "report.json"), JSON.stringify(report, null, 2) + "\n");
  console.log(output);
}
