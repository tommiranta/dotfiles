# dotfiles

chezmoi-managed dotfiles for macOS. One `isWork` flag decides what a machine gets.

## Bootstrapping a fresh machine

```sh
sh -c "$(curl -fsLS get.chezmoi.io)"          # chezmoi itself, no Homebrew needed
chezmoi init --apply https://github.com/tommiranta/dotfiles.git
```

It asks "Is this a work machine" once and stores the answer in `~/.config/chezmoi/chezmoi.toml`.

Use the HTTPS URL on first run. The SSH remote needs `~/.ssh/id_github`, which this repo
places but a new machine does not have yet. Switch the remote to
`git@github-personal:tommiranta/dotfiles.git` afterwards.

What `--apply` does, in order:

1. `run_once_before_10_initial_setup.sh` installs Homebrew and oh-my-zsh.
2. `run_once_before_30_install_packages.sh` installs the Brewfile, then kitty, tpm, uv
   and claude-code. `gpg` arrives here.
3. Every managed file is written, `.claude/settings.json` among them.

The `before` in those names is load-bearing. chezmoi applies targets in alphabetical
order, and `.claude/settings.json` sorts ahead of `10_initial_setup.sh`, so without it
the settings file renders before Homebrew exists.

### Work machines: the two keys

Two things are imported by hand after the bootstrap, because neither can be scripted
safely. Nothing fails while they are missing: the pieces that need them are simply left
out, and the next `chezmoi apply` picks them up.

```sh
# work machines only, after the bootstrap above
gpg --import <secret key>                 # from 1Password
cp <work ssh key> ~/.ssh/dealfront_ghe    # from 1Password
chmod 600 ~/.ssh/dealfront_ghe
chezmoi apply                             # autoMode and gh-notif-prune appear
```

**The GPG key** decrypts the `autoMode` block in `.claude/settings.json`, which names
production buckets, internal hosts and paths to files holding secrets. This repo is
public, so that block is committed encrypted in
`.chezmoitemplates/claude-automode.json.asc` and decrypted at apply time with key
`CAE316A66BC962AF`. The template checks for gpg and for the key in the keyring, and omits
`autoMode` when either is absent. Verified for all four states, each rendering valid JSON:
work with the key, work with gpg but an empty keyring, work with no gpg at all, and
personal.

**The work SSH key** reaches df-github. `.chezmoiexternal.toml.tmpl` is gated on
`~/.ssh/dealfront_ghe` existing rather than on `isWork` alone, so a machine without it
declares no external and the apply finishes instead of dying on a clone it cannot
authenticate.

A personal machine needs neither. Go templates do not evaluate an untaken branch, so the
decrypt never runs there.

## What `isWork` changes

| | Work | Personal |
| --- | --- | --- |
| Brew packages | adds the data and cloud tooling, dbeaver, pritunl, rapidapi, slack, zoom | adds balenaetcher, discord, qmk-toolbox, raspberry-pi-imager |
| `.claude/settings.json` | `hooks`, `enabledPlugins`, `extraKnownMarketplaces`, and encrypted `autoMode` | the common keys only |
| launchd jobs | gh-notif-prune, daily-standup | none |
| `Code/gh-notif-prune` | cloned from df-github | not cloned |

## Gotchas

**`private_` is not secret.** It means `chmod 600` on the applied file. `private_dot_ssh/config`
is committed in full and this repo is public.

**chezmoi and herdr both write `.claude/settings.json`.** herdr owns
`~/.claude/hooks/herdr-agent-state.sh` and registers it in the settings file; chezmoi owns
the settings file itself. They agree today, because the `hooks` block here reproduces what
herdr registers, gated on that script existing rather than on `isWork` so a personal
machine running herdr keeps it too. If herdr changes its registration in a future
integration version, chezmoi will revert it on the next apply. The fix then is to copy
herdr's new block into `dot_claude/settings.json.tmpl`, not to stop managing the file.

**Editing a `run_once_` script makes it run again.** They are keyed on the SHA256 of their
contents, so any change re-runs them on the next apply. That is cheap by design: `brew
bundle` runs with `--no-upgrade`, and kitty, tpm, uv and claude-code are each guarded on
already being present, so a re-run installs only what is genuinely missing.

**Nothing here upgrades anything.** `brew bundle` would upgrade outdated dependencies by
default, which on a re-run would mean upgrading node under the global npm packages
claude-code is one of. Upgrading is a deliberate `brew upgrade`, not a side effect of
editing the package list.

**`run_once_before_10` deletes `~/.oh-my-zsh` before installing it.** Only when
`.oh-my-zsh/.git` is absent, so a working install is never touched, but it is the one
destructive line in the bootstrap.

**Nothing re-applies files mid-bootstrap.** The before-scripts return, then chezmoi writes
every managed file. The oh-my-zsh installer runs with `--keep-zshrc` so it does not write
a `.zshrc` that chezmoi is about to overwrite anyway.

## Day to day

```sh
chezmoi edit <file>     # edit the source
chezmoi diff            # preview
chezmoi apply           # write it out
chezmoi cd              # drop into the source repo
```
