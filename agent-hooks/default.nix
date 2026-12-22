# Claude Code status line and attribution, plus agent hooks: a Git-state check
# before a turn ends and desktop notifications when an agent waits for input.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  profileBin = "${config.home.profileDirectory}/bin";

  # Model, context use, and rate-limit use; missing fields are skipped.
  statusLine = pkgs.writeShellScript "claude-statusline" ''
    exec ${lib.getExe pkgs.jq} -r '
      def pct($label): if type == "number" then "\($label) \(round)%" else empty end;
      [
        (.model.display_name // "Claude"),
        (.context_window.used_percentage | pct("ctx")),
        (.rate_limits.five_hour.used_percentage | pct("5h")),
        (.rate_limits.seven_day.used_percentage | pct("7d"))
      ] | join(" · ")
    '
  '';

  doneCheck = pkgs.writeShellScriptBin "agent-done-check" ''
    export PATH=${lib.makeBinPath [ pkgs.git ]}:$PATH
    exec ${lib.getExe pkgs.python3} -I ${./done-check.py}
  '';

  # Claude Code sends the event on stdin; Codex passes it as the last argument.
  agentNotify = pkgs.writeShellScriptBin "agent-notify" ''
    export PATH=${
      lib.makeBinPath [
        pkgs.jq
        pkgs.libnotify
      ]
    }:$PATH
    agent="''${1:-agent}"
    if [ "$agent" = codex ]; then event="''${2:-{\}}"; else event="$(cat)"; fi
    body="$(printf '%s' "$event" | jq -r '(.message // ."last-assistant-message" // "Waiting for you") | tostring | .[0:240]' 2>/dev/null)"
    where="$(printf '%s' "$event" | jq -r '(.cwd // "") | split("/") | last // ""' 2>/dev/null)"
    case "$agent" in claude) name="Claude Code" ;; codex) name="Codex" ;; *) name="$agent" ;; esac
    notify-send --app-name="$name" "$name''${where:+ · $where}" "''${body:-Waiting for you}" || true
  '';

  # Claude Code also edits settings.json, so merge these keys instead of owning the file.
  claudeSettings = pkgs.writeText "claude-settings-merge.jq" ''
    def hook($event; $command; $matcher):
      .hooks[$event] = (
        ((.hooks[$event] // [])
          | map(select(any(.hooks[]?; (.command // "") == $command) | not)))
        + [{hooks: [{type: "command", command: $command, timeout: 15}]}
            + (if $matcher == "" then {} else {matcher: $matcher} end)]
      );
    .attribution = {commit: "", pr: ""}
    | .statusLine = {type: "command", command: $statusline}
    | hook("Stop"; $doneCheck; "")
    | hook("Notification"; $notify; "permission_prompt|idle_prompt")
  '';
in
{
  home.packages = [
    doneCheck
    agentNotify
  ];
  home.file.".claude/statusline".source = statusLine;

  home.activation.mergeAgentSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if [[ -v DRY_RUN ]]; then
      echo "Would merge agent settings into ~/.claude/settings.json and ~/.codex/config.toml"
    else
      settings="$HOME/.claude/settings.json"
      mkdir -p "$HOME/.claude"
      [ -s "$settings" ] || echo '{}' > "$settings"
      tmp="$(mktemp "$settings.XXXXXX")"
      if ${lib.getExe pkgs.jq} \
          --arg statusline "$HOME/.claude/statusline" \
          --arg doneCheck "${profileBin}/agent-done-check" \
          --arg notify "${profileBin}/agent-notify claude" \
          -f ${claudeSettings} "$settings" > "$tmp"; then
        chmod --reference="$settings" "$tmp"
        mv -f "$tmp" "$settings"
      else
        rm -f "$tmp"
        echo "Warning: could not merge Claude Code settings into $settings" >&2
      fi

      # Codex has no waiting event; its notify program runs when a turn completes.
      codex="$HOME/.codex/config.toml"
      if [ -f "$codex" ] && ! grep -q '^notify[[:space:]]*=' "$codex"; then
        sed -i '1i notify = ["${profileBin}/agent-notify", "codex"]' "$codex"
      fi
    fi
  '';
}
