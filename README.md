# Orchard

Provision an Apple Silicon Mac running macOS 26 or later. The `container` formula requires both.
Install the Command Line Tools if prompted when cloning the repository.

```sh
git clone https://github.com/andrewshawcare/orchard.git
cd orchard
./provision.sh
```

Edit [Brewfile](Brewfile) to choose Homebrew packages, casks, fonts and Mac App Store apps.
Use the numeric App Store ID for each `mas` entry. The list starts empty.
Orchard installs missing packages without requesting routine upgrades or removing other packages.
Claude Code keeps its native installer and automatic updates.

Run `./test.sh` to check the installed packages and settings.
