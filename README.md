# nixos-config

[![check](https://github.com/2ve2/nixos-config/actions/workflows/check.yml/badge.svg)](https://github.com/2ve2/nixos-config/actions/workflows/check.yml)

My personal NixOS flake. One laptop, one `flake.lock`, zero "it worked
yesterday". Everything from the kernel to the color of the cursor is declared
here, pinned, and rebuilt from scratch on demand. Rolling back is a reboot away,
so breaking things is just research.

It is tuned for one machine and one person. Borrow freely, but read before you
`switch`.

## What's inside

- **NixOS 26.05** with **Home Manager** as a NixOS module: one switch activates
  both.
- **Desktop:** niri (scrollable tiling) with the Noctalia shell, GDM login,
  English/Arabic keyboard on Caps Lock, one palette (Midnight Ink) for niri,
  Noctalia, Ghostty, Starship, and GTK apps through Stylix.
- **Hardware:** Intel + NVIDIA PRIME offload, PipeWire with an RNNoise
  microphone, Bluetooth, firmware updates (fwupd), disk health (smartd).
- **AI tooling:** Claude Code, Codex, OpenCode, Pi (coding and reverse
  engineering profiles), voice dictation and voice actions with Whisper on the
  GPU, shared agent instructions, curated skills, and agent hooks.
- **Dev:** Docker, direnv with nix-direnv, VS Code, Bun, Node, Python, and the
  usual CLI suspects.
- **Housekeeping:** weekly Nix garbage collection and store optimisation, weekly
  Docker prune, systemd-oomd so a runaway process gets killed instead of the
  desktop freezing.
- **Secrets:** sops-nix with age. Secrets live encrypted in `secrets/` and are
  decrypted to `/run/secrets` at activation.

## Layout

```
flake.nix            inputs and the nixosConfigurations.nixos output
system/              NixOS modules (configuration.nix is the entry point)
home/home.nix        Home Manager entry point
home/ai/             AI tools, agent instructions, skills, Pi, voice
home/apps/           applications, VS Code, browser
home/desktop/        niri, Noctalia, cursor, theme (Stylix)
home/terminal/       shell, Ghostty, Git, Starship, CLI tools
packages/            custom packages
secrets/             sops-encrypted secrets
```

## Daily use

```bash
just check       # evaluate the flake (no build)
just lint        # statix and deadnix
just fmt-check   # formatting check (just fmt to fix)
just preview     # build and show what would change
just switch      # activate
just status      # list generations
```

CI runs `check`, `lint`, and `fmt-check` on every push.

## Notes

- New `.nix` files must be staged (`git add`) before evaluating; flakes ignore
  untracked files.
- `AGENTS.md` holds the rules coding agents follow in this repository.
- Secrets are edited with `sops secrets/<file>.yaml`. The age private key never
  enters this repository.
