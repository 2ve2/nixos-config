# Repository guidance

NixOS configuration for one laptop (host `nixos`, user `lord2ve`). Home Manager
runs as a NixOS module, so one `just switch` activates both.

## Layout

- `flake.nix`: inputs and the single `nixosConfigurations.nixos` output.
- `system/`: NixOS modules. `configuration.nix` is the entry point and lists the
  imports. `hardware-configuration.nix` is generated: do not edit it.
  `desktop-services.nix` holds the services the niri session uses; GDM is the
  login screen and there is no GNOME session.
- `home/home.nix`: Home Manager entry point. Keep its import order, which sets
  the order of installed packages.
  - `home/ai/`: AI tools, agent instructions, skills, Pi profiles, voice, and
    agent hooks.
  - `home/apps/`, `home/desktop/` (niri, Noctalia), `home/terminal/`.
- `packages/`: custom packages. `tests/`: fixtures used by packages.
- `.github/workflows/check.yml`: CI runs `just check`, `just lint`, and
  `just fmt-check` on every push.

## Workflow

- Stage new files with `git add` before evaluating; flakes ignore untracked files.
- After a change, run `just check`, `just lint`, and `just fmt-check`, then
  `just preview` to see what changes. Report failures; never activate to test.
- `just switch` activates the system: ask before running it. `nixos-rebuild`
  without `--flake` uses `/etc/nixos`, which is empty.
- For a refactor that should change nothing, compare
  `nix eval --raw .#nixosConfigurations.nixos.config.system.build.toplevel.drvPath`
  before and after; it must be identical.
- Commit as the user, with no AI co-author trailer, using conventional commits
  (`feat:`, `fix:`, `chore:`, `refactor:`, `ci:`). A commit-msg hook enforces the
  format and gitleaks scans each commit. Push to `main` only when asked, then wait
  for CI.

## Rules

- Give each setting one owner: NixOS for system services and system-wide
  packages, Home Manager for user apps and preferences.
- Prefer plain option definitions in a file named after the feature. Add enable
  options or abstractions only for a real need.
- Keep secrets (tokens, passwords, private keys) out of Git and the Nix store.
- Update `flake.lock` only in its own commit, after a preview.
- Do not change `system.stateVersion` or `home.stateVersion`.
- `home/ai/agent-instructions.md` is the global instruction file for Claude
  Code, Codex, and OpenCode; `home/ai/pi-base/AGENTS.md` is Pi's. A change there
  affects every session of those agents.
- `home/ai/pi-re` requires an approved isolated lab before running unknown
  executable samples. Keep that rule when updating its files.
