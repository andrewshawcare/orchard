import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

// provision.sh passes one complete, validated profile on stdin.
const { dock, keyboard, mouse, trackpad } = JSON.parse(readFileSync(0, "utf8"));
const apply = process.argv[2] === "apply";

// Keep the macOS domains, keys and types here. Profiles supply only values.
const settings = [
  ["com.apple.dock", "autohide", "boolean", dock.autoHide],
  ["com.apple.dock", "show-recents", "boolean", dock.showRecents],
  ["-globalDomain", "KeyRepeat", "integer", keyboard.repeat],
  ["-globalDomain", "InitialKeyRepeat", "integer", keyboard.initialRepeat],
  ["-globalDomain", "com.apple.mouse.scaling", "float", mouse.speed],
  ["-globalDomain", "com.apple.trackpad.scaling", "float", trackpad.speed],
  ["com.apple.AppleMultitouchTrackpad", "Clicking", "boolean", trackpad.tapToClick],
  ["com.apple.finder", "NewWindowTarget", "string", "PfHm"],
  ["com.apple.screensaver", "askForPassword", "boolean", true],
  ["com.apple.screensaver", "askForPasswordDelay", "integer", 0],
];

function run(command, ...args) {
  return execFileSync(command, args, { encoding: "utf8", stdio: ["ignore", "pipe", "inherit"] }).trimEnd();
}

function remainingIcons() {
  if (!dock.remove.length) return [];
  const labels = new Set(run("dockutil", "--list").split("\n").map(line => line.split("\t")[0]));
  return dock.remove.filter(label => labels.has(label));
}

if (apply) {
  for (const [domain, key, type, value] of settings) {
    run("defaults", "write", domain, key, "-" + type, String(value));
  }
  for (const label of remainingIcons()) {
    run("dockutil", "--remove", label, "--no-restart");
  }
  run("killall", "Dock");
}

for (const [domain, key, type, value] of settings) {
  const actualType = run("defaults", "read-type", domain, key).split(" ").at(-1);
  const actual = run("defaults", "read", domain, key);
  const matches = type === "float"
    ? actual !== "" && Math.fround(Number(actual)) === Math.fround(value)
    : actual === String(type === "boolean" ? Number(value) : value);
  if (actualType !== type || !matches) {
    console.error(`${domain} ${key}: expected ${type} ${value}, got ${actualType} ${actual}`);
    process.exitCode = 1;
  }
}
for (const label of remainingIcons()) {
  console.error(`Still in the Dock: ${label}`);
  process.exitCode = 1;
}
