# foxpixelhq/homebrew-tap

Homebrew formulae for [Bulbboard](https://bulbboard.com): one local page for all your Claude Code sessions.

> **Not public yet.** This repository and the Bulbboard releases it points to are published together, at
> the first release. Until then `Formula/bulbboard.rb` carries a placeholder version (`0.0.0`) and sha256
> (all zeros) and cannot be installed.

## Install

```sh
brew install foxpixelhq/tap/bulbboard
bulbboard setup
```

`brew install` only puts Bulbboard and its Node dependency in the Homebrew prefix. `bulbboard setup` is a
separate step: it shows every change before it makes it (status line, skills, Start at login and, if
Xcode's command line tools are there, the Bulbboard app in `~/Applications`). Bulbboard needs macOS,
Node 24.3 or newer (the formula depends on Homebrew's `node`) and Claude Code 2.1.314 or newer.

Linux: use npm (`npm i -g bulbboard`), not this tap.

## Update

```sh
brew upgrade foxpixelhq/tap/bulbboard
```

Bulbboard's page shows this command when an update is available, and restarts the server after it.

## Uninstall

Run `bulbboard setup --remove` first, so the status line, Start at login and the app do not point at
something that is gone, then:

```sh
brew uninstall bulbboard
brew untap foxpixelhq/tap
```

## For the maintainer

The formula installs the same tarball that goes to npm: `bulbboard-X.Y.Z.tgz` from the GitHub Release.
`npm run package` in the Bulbboard repository builds it and renders `dist/release/bulbboard.rb`.

At release time, after the GitHub Release exists, either copy that file to `Formula/bulbboard.rb`, or fill
the formula in this repository from the tarball:

```sh
script/fill-formula path/to/bulbboard-X.Y.Z.tgz      # release URL for vX.Y.Z and the tarball's real sha256
```

then:

```sh
brew audit --strict --online foxpixelhq/tap/bulbboard
brew install --build-from-source foxpixelhq/tap/bulbboard && brew test foxpixelhq/tap/bulbboard
```

and open a pull request (`main` is protected). `.github/workflows/tests.yml` runs the same checks in CI and
refuses a formula that still has the placeholder.

### Try a tarball locally, without touching a remote

```sh
brew tap-new --no-git bulbboard-local/test
script/fill-formula dist/release/bulbboard-X.Y.Z.tgz --url file://$PWD/dist/release/bulbboard-X.Y.Z.tgz \
  --formula "$(brew --repository bulbboard-local/test)/Formula/bulbboard.rb"   # after copying Formula/bulbboard.rb there
brew install --formula bulbboard-local/test/bulbboard && brew test bulbboard-local/test/bulbboard
brew uninstall bulbboard && brew untap bulbboard-local/test
```

The test of `script/fill-formula` is `test/fill-formula.sh`.
