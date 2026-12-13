# woud420 Homebrew tap

## Code Review Graph

Install the [native Rust build](https://github.com/woud420/code-review-graph/releases) on Apple Silicon or x86-64 Linux.

```sh
brew install woud420/tap/code-review-graph
brew test woud420/tap/code-review-graph
brew update
brew upgrade woud420/tap/code-review-graph
```

This installs `code-review-graph`, `crg-daemon` and `crg-render-pr-comment`
with the full grammar pack. Python is optional and the separate local
embedding builds remain available as workflow artifacts. For Codex, use the
absolute path printed by `echo "$(brew --prefix)/bin/code-review-graph"`
and the argument `serve`. Check `command -v code-review-graph` for an
older executable earlier on PATH.

The [updater](https://github.com/woud420/homebrew-tap/actions/workflows/update-code-review-graph.yml)
checks for new stable `native-vMAJOR.MINOR.PATCH.BUILD` releases every six
hours and on manual dispatch. The last number distinguishes builds of
the same CLI version. Updates require matching release digests and
`SHA256SUMS`, followed by tests on both platforms. Only the final job
can commit the tested formula to this tap. It uses the tap's own workflow
token. Run `brew uninstall woud420/tap/code-review-graph` to remove it.

## Kickstart

Homebrew distribution for [kickstart](https://github.com/woud420/kickstart),
the deterministic repository scaffolding CLI.

```bash
brew install woud420/tap/kickstart
brew update
brew upgrade woud420/tap/kickstart
brew uninstall woud420/tap/kickstart
```

You can also add the tap explicitly with `brew tap woud420/tap`.

Supported targets: Apple Silicon on macOS 15+, and Linux x86_64/arm64 with
glibc 2.39+ (tested on Ubuntu 24.04). The formula uses tagged release binaries
and verifies SHA-256; Python and CLI dependencies are bundled. Intel macOS
and other platforms use kickstart's source/wheel installation instructions.

Use Homebrew to manage this installation. The public launcher rejects
`kickstart install`, `kickstart upgrade`, and `kickstart uninstall`, including
the internal upgrade handoff. The executable under `libexec` is internal;
invoke the public launcher. An older `~/.local/bin/kickstart` may shadow it:
remove that standalone installation before switching, and check
`command -v kickstart` afterward.

Release builds enable pseudonymous telemetry by default. Run
`kickstart telemetry disable` to opt out. Package smoke tests set
`KICKSTART_TELEMETRY_DISABLED=1`.

### Kickstart maintenance

The upstream release workflow generates the formula from all three release
archives and checksums, tests package installation, scaffolding, ownership
guards, upgrade from v0.4.5, and uninstall on each native target, then updates
`Formula/kickstart.rb`. It uses a dedicated token restricted to this repository
with Contents read/write. This tap's own CI verifies direct formula changes.

See the [upstream Homebrew runbook](https://github.com/woud420/kickstart/blob/master/docs/operations/homebrew.md)
for credential setup and manual recovery. The release integration is maintained
in the upstream repository.
