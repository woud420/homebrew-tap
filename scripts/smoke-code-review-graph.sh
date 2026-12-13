#!/usr/bin/env bash
set -euo pipefail

export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1 HOMEBREW_NO_ANALYTICS=1
name=code-review-graph
formula="crg-ci/tap/$name"
tap="$(brew --repository)/Library/Taps/crg-ci/homebrew-tap"
if [[ -e "$tap" || -e "$(brew --cellar)/$name" ]]; then
  echo "This smoke test needs an unused crg-ci/tap and no existing $name installation." >&2
  exit 1
fi

scratch="$(mktemp -d)"
export XDG_CONFIG_HOME="$scratch/config"
mkdir -p "$tap/Formula"
cleanup() {
  if brew list --versions "$formula" >/dev/null 2>&1; then
    brew uninstall "$formula"
  fi
  rm -rf "$tap" "$scratch"
}
trap cleanup EXIT
git -C "$tap" init --quiet
git -C "$tap" remote add origin https://github.com/woud420/homebrew-tap
cp -f "$1" "$tap/Formula/$name.rb"
if brew help trust >/dev/null 2>&1; then
  brew trust crg-ci/tap
fi
brew readall --os=all --arch=all crg-ci/tap
brew style "$formula"
brew audit --formula "$formula"
brew install --formula "$formula"
brew test "$formula"
brew uninstall "$formula"
test ! -d "$(brew --cellar)/$name"
for command in code-review-graph crg-daemon crg-render-pr-comment; do
  test ! -L "$(brew --prefix)/bin/$command"
done
