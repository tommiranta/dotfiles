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

### Work machines: the GPG step

`.claude/settings.json` carries an `autoMode` block naming production buckets, internal
hosts and paths to files holding secrets. This repo is public, so that block is committed
encrypted in `.chezmoitemplates/claude-automode.json.asc` and decrypted at apply time with
GPG key `CAE316A66BC962AF`.

A fresh machine has no private key, and nothing can safely install one for you. So:

```sh
# after the bootstrap above, on a work machine only
gpg --import <your-secret-key>     # from 1Password
chezmoi apply                      # autoMode appears
```

Until the key is imported, the template leaves `autoMode` out rather than failing, and the
next `chezmoi apply` picks it up. Verified for all four states: work with the key, work
with gpg but no key, work with no gpg at all, and personal. Each renders valid JSON.

A personal machine never decrypts anything, because Go templates do not evaluate an
untaken branch. It needs no GPG key.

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

**Editing a `run_once_` script makes it run again.** They are keyed on the SHA256 of their
contents, so any change re-runs them on the next apply.

**`.chezmoiexternal.toml.tmpl` clones from df-github on work machines.** That needs
`~/.ssh/dealfront_ghe` loaded, so it fails on a fresh machine until the work SSH key is in
place.

## Day to day

```sh
chezmoi edit <file>     # edit the source
chezmoi diff            # preview
chezmoi apply           # write it out
chezmoi cd              # drop into the source repo
```
