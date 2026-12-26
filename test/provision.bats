#!/usr/bin/env bats

setup() {
  bats_require_minimum_version 1.5.0
  root="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
  export HOME="$BATS_TEST_TMPDIR"
  mkdir -p "$HOME/bin"
  for command in brew claude curl npm defaults dockutil killall; do
    ln -s "$BATS_TEST_DIRNAME/fake-mac" "$HOME/bin/$command"
  done
  export PATH="$HOME/bin:$PATH"
  cd "$HOME" || return
  printf 'App Store\tfile:///Applications/App%%20Store.app\n' > icons
}

@test "no arguments preserves the original workstation settings" {
  "$root/provision.sh"
  grep -Fx 'brew bundle install --no-upgrade --file=Brewfile' log
  grep -Fx 'brew bundle check --no-upgrade --file=Brewfile' log
  grep -Fx 'defaults write com.apple.dock autohide -boolean true' log
  grep -Fx 'defaults write com.apple.dock show-recents -boolean false' log
  grep -Fx 'defaults write -globalDomain KeyRepeat -integer 2' log
  grep -Fx 'defaults write com.apple.screensaver askForPasswordDelay -integer 0' log
  grep -Fx 'dockutil --remove App Store --no-restart' log
  grep -Fx 'killall Dock' log
  : > log
  "$root/test.sh"
  run -1 grep -E 'write |killall|--remove|bundle install|npm ci' log
}

@test "a relative profile is validated once and survives changes during install" {
  export REPLACE_PROFILE="$HOME/my settings.json"
  sed -e 's/"speed": 3/"speed": 1.5/g' -e 's/"tapToClick": true/"tapToClick": false/' \
    "$root/profiles/visible-dock.json" > "$REPLACE_PROFILE"
  "$root/provision.sh" 'my settings.json'
  grep -Fx '{}' "$REPLACE_PROFILE"
  grep -Fx 'defaults write com.apple.dock autohide -boolean false' log
  grep -Fx 'defaults write -globalDomain com.apple.mouse.scaling -float 1.5' log
  grep -Fx 'defaults write com.apple.AppleMultitouchTrackpad Clicking -boolean false' log
  run -1 grep -F 'dockutil' log
  run "$root/test.sh"
  [ "$status" -ne 0 ]
  [[ $output == *autohide* ]]
}

@test "all shipped profiles validate offline without touching the machine" {
  for profile in "$root"/profiles/*.json; do
    "$root/provision.sh" --validate "$profile"
  done
  [ ! -e log ]
}

@test "invalid profiles stop before bundle, installers, defaults or Dock changes" {
  for change in 's/"tapToClick": true/"tapToClick": 1/' 's/"speed": 3/"speed": 4/' \
    's/"repeat": 2/"repeat": 0/' 's/"Safari"/"all"/' 's/"Safari"/"--allhomes"/' \
    's/"Safari"/"Maps"/' 's/"mouse":/"typo": 1, "mouse":/' 's/"mouse"/"mice"/' 's/{/!/'; do
    sed "$change" "$root/profiles/default.json" > invalid.json
    run "$root/provision.sh" invalid.json
    [ "$status" -eq 1 ]
    [[ $output == *schema-once:* ]]
  done
  run -1 grep -v '^npm ci ' log
}

@test "missing files and extra arguments fail before bootstrap" {
  run "$root/provision.sh" missing.json
  [ "$status" -eq 2 ]
  run "$root/provision.sh" first.json second.json
  [ "$status" -eq 2 ]
  [ ! -e log ]
}

@test "a failed package install prevents preference writes" {
  export BUNDLE_STATUS=17
  run "$root/provision.sh"
  [ "$status" -eq 17 ]
  run -1 grep -E 'defaults|dockutil|killall' log
}

@test "a Mac with brew but no Node installs the validator prerequisites first" {
  export NODE_BINARY
  NODE_BINARY=$(command -v node)
  for command in dirname cat ln; do
    ln -s "$(command -v "$command")" "$HOME/bin/$command"
  done
  PATH="$HOME/bin" "$root/provision.sh" "$root/profiles/visible-dock.json"
  [ "$(head -1 log)" = 'brew install node' ]
  grep -Fx 'defaults write com.apple.dock show-recents -boolean true' log
}

@test "a second run leaves already removed icons alone" {
  "$root/provision.sh"
  "$root/provision.sh"
  [ "$(grep -c 'dockutil --remove' log)" -eq 1 ]
}

@test "verification rejects a string that looks like the requested number" {
  "$root/provision.sh"
  defaults write -globalDomain com.apple.mouse.scaling -string 3
  run "$root/test.sh"
  [ "$status" -eq 1 ]
  [[ $output == *com.apple.mouse.scaling* ]]
}
