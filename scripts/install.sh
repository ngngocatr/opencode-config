#!/usr/bin/env bash
set -euo pipefail

dry_run=false
skip_external_plugins=false

for argument in "$@"; do
  case "$argument" in
    --dry-run) dry_run=true ;;
    --skip-external-plugins) skip_external_plugins=true ;;
    *)
      printf 'Unknown option: %s\n' "$argument" >&2
      exit 2
      ;;
  esac
done

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
timestamp="$(date +%Y%m%d-%H%M%S)"
backup_dir="${config_dir}.backup-${timestamp}"

run() {
  if "$dry_run"; then
    printf '+ '
    printf '%q ' "$@"
    printf '\n'
  else
    "$@"
  fi
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || {
    printf 'Missing required command: %s\n' "$1" >&2
    exit 1
  }
}

require_command git
require_command npm
require_command bun

if [ -e "$config_dir" ]; then
  run cp -a "$config_dir" "$backup_dir"
  printf 'Backup: %s\n' "$backup_dir"
fi

run mkdir -p "$config_dir"
run cp -a "$repo_dir/AGENTS.md" "$repo_dir/opencode.json" "$repo_dir/tui.json" "$repo_dir/package.json" "$repo_dir/package-lock.json" "$repo_dir/bun.lock" "$config_dir/"
run cp -a "$repo_dir/agents" "$repo_dir/instructions" "$repo_dir/skills" "$repo_dir/plugins" "$repo_dir/opencode-skills-sidebar" "$config_dir/"

if ! "$dry_run"; then
  (
    cd "$config_dir"
    npm ci
    cd opencode-skills-sidebar
    bun install --frozen-lockfile
    bun run build
  )
fi

if ! "$skip_external_plugins"; then
  if ! "$dry_run"; then
    if [ ! -d "$config_dir/opensploit-plugin/.git" ]; then
      git clone https://github.com/silicon-works/opensploit-plugin.git "$config_dir/opensploit-plugin"
    fi
    (
      cd "$config_dir/opensploit-plugin"
      bun install --frozen-lockfile
      bun run build
    )

    if [ ! -d "$config_dir/plugins/opencode-vilao-provider/.git" ]; then
      git clone https://github.com/jus1-c/opencode-vilao-provider.git "$config_dir/plugins/opencode-vilao-provider"
    fi
    (
      cd "$config_dir/plugins/opencode-vilao-provider"
      npm ci
      npm run build
    )
  else
    printf '+ clone/build OpenSploit and Vilao external plugins\n'
  fi
fi

printf 'Installed OpenCode config at %s\n' "$config_dir"
printf 'Run: cd %s && opencode debug config\n' "$config_dir"
