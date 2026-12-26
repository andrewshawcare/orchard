# Orchard

Provision an Apple Silicon Mac running macOS 26 or later. The [container formula](https://formulae.brew.sh/formula/container) requires both.

```sh
git clone https://github.com/andrewshawcare/orchard.git
cd orchard
./provision.sh
```

Install the Command Line Tools if prompted when cloning. Run Orchard as your usual macOS user.
Homebrew may ask for your administrator password during setup.

## Choose a profile

With no arguments Orchard uses [default.json](profiles/default.json). It hides the Dock, disables recent apps and removes the 15 listed icons. To leave existing icons in place and show the Dock and recent apps, run

```sh
./provision.sh profiles/visible-dock.json
```

An empty removal list leaves the Dock's contents alone. Switching profiles does not restore icons removed on an earlier run.

To create your own profile, copy either JSON file and pass its path directly. Relative paths start in the directory where you run the command.

```sh
cp profiles/default.json ~/my-mac.json
# Edit ~/my-mac.json before applying it.
./provision.sh ~/my-mac.json
./test.sh ~/my-mac.json
```

Each profile is complete. The [schema](profile.schema.json) requires the Dock options, keyboard repeat and initial delay (whole numbers from 1 to 120), mouse and trackpad speeds (0 to 3), and tap to click. The Dock removal list accepts unique item names. Orchard rejects unknown keys and reserved bulk removals.

All profiles open new Finder windows in the home folder and set the screensaver password preference to require a password immediately.

## What changes

1. On the first run, Orchard installs Homebrew and Node if needed. If you already use Node, use version 22.18 or newer with npm. Orchard installs the locked SchemaOnce CLI in the checkout.
2. SchemaOnce validates the whole profile. Failure stops the run before Bundle, Claude Code or any preference writes. Only bootstrap dependencies and their shell setup can precede validation.
3. Orchard disables Homebrew analytics and runs `brew bundle install --no-upgrade`. Edit the [Brewfile](Brewfile) to change the shared tools, applications and fonts. Add Mac App Store apps by numeric ID. Orchard does not request routine upgrades or remove unlisted packages. Claude Code keeps its native installer and automatic updates.
4. Orchard checks the installed tools, writes the validated settings, restarts the Dock and reads the results back. Later failures stop the run without rolling back earlier steps.

## Check without provisioning

With Node and npm available, install the local validator once. Validation and verification do not install workstation packages or write preferences.

```sh
npm ci --ignore-scripts
./provision.sh --validate profiles/visible-dock.json
./test.sh profiles/visible-dock.json
```

`--validate` checks the JSON alone. `./test.sh` also checks the installed bundle, Claude Code, preferences and Dock icons against the chosen profile. Both commands default to [default.json](profiles/default.json).

## Development

Run `npm test` with Bats installed and `./lint.sh` with ShellCheck installed. The tests use the installed SchemaOnce CLI, simulate package and Dock operations, and use disposable preference files on macOS.
