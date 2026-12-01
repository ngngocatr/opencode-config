# OpenCode WSL Config

Portable OpenCode configuration for a new WSL machine. It includes agents,
skills, plugins, MCP servers, provider definitions, and permission rules.

No credential, account file, cache, log, backup, or installed dependency is
committed.

## What this installs

- `opencode.json`, `tui.json`, and `AGENTS.md`
- Primary agents: `chat`, `config`, and `devops`
- Skills and instructions included in this repository
- Local plugins: quota, caveman, OpenSploit wrapper, and pentest instructions
- MCP configuration for CodeGraph, optional CloakBrowser, Burp, and GitHub
- Provider definitions for Vilao, Google/Antigravity, and optional KiroBot

The configuration starts with model `vilao/chib/deepseek-v4.1-flash`. Change
`model` in `opencode.json` after installation if that provider is unavailable.

## Before you start

Use Ubuntu or another Debian-based WSL distribution. Run these commands inside
WSL, not PowerShell.

Required:

- WSL 2 with Ubuntu
- Git
- Node.js 22 or newer with npm
- Bun
- OpenCode

Optional integrations:

- CodeGraph CLI for CodeGraph MCP
- Burp Suite MCP listening on `http://127.0.0.1:9876/`
- GitHub personal access token for GitHub MCP
- Vilao, Google/Antigravity, or KiroBot account credentials

## Install from a clean WSL machine

### 1. Update WSL packages

```bash
sudo apt update
sudo apt install -y curl git ca-certificates build-essential
```

### 2. Install Node.js 22 and Bun

```bash
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt install -y nodejs
curl -fsSL https://bun.sh/install | bash
source ~/.bashrc
node --version
npm --version
bun --version
```

If your shell is Zsh, run `source ~/.zshrc` instead.

### 3. Install OpenCode

Follow current official OpenCode installation guide:

```text
https://opencode.ai/docs
```

Confirm command is available:

```bash
opencode --version
```

### 4. Clone this repository

```bash
git clone https://github.com/ngngocatr/opencode-config.git ~/opencode-config
cd ~/opencode-config
```

### 5. Install configuration

```bash
chmod +x scripts/install.sh
./scripts/install.sh
```

Installer creates timestamped backup in `~/.config/opencode.backup-*` before
replacing files. It copies managed configuration, installs root npm packages,
builds sidebar plugin, and clones/builds required external plugins.

Preview changes without writing files:

```bash
./scripts/install.sh --dry-run
```

Skip external OpenSploit and Vilao plugins:

```bash
./scripts/install.sh --skip-external-plugins
```

Without external plugins, change default model and remove corresponding plugin
entries from `~/.config/opencode/opencode.json` before starting OpenCode.

## Configure access after install

Never paste secrets into `opencode.json` or commit `.env`.

### GitHub MCP

Create fine-grained GitHub token with only needed repository permissions. Export
it in current shell:

```bash
export GITHUB_PERSONAL_ACCESS_TOKEN='replace-with-your-token'
```

Persist environment variables securely using shell profile, password manager,
or secret manager. Do not add real token to `.env.example`.

### KiroBot providers

Optional. Export only if you use those models:

```bash
export KIROBOT_CLAUDE_API_KEY='replace-with-your-key'
export KIROBOT_GPT_API_KEY='replace-with-your-key'
```

### Google/Antigravity

Run authentication flow supplied by `opencode-antigravity-auth`. Account state
remains local in `~/.config/opencode/` and is ignored by Git.

### Burp and CloakBrowser

Burp MCP is enabled by default. Disable it if Burp is not running:

```json
"burp": { "enabled": false }
```

CloakBrowser is disabled by default. Enable only after installing its runtime
and reviewing browser automation permissions.

## Verify installation

```bash
cd ~/.config/opencode
opencode debug config
opencode
```

Expected: config loads without validation error. Agents, skills, and enabled MCP
servers appear after OpenCode starts. Quit and restart OpenCode after every
configuration change because configuration is loaded at startup.

## Update configuration

```bash
cd ~/opencode-config
git pull --ff-only
./scripts/install.sh
```

Read `git log --oneline -10` and `git diff HEAD@{1}..HEAD` before applying an
update. Installer creates new backup every run.

## Roll back

List backups:

```bash
ls -d ~/.config/opencode.backup-*
```

Restore one backup after closing OpenCode:

```bash
mv ~/.config/opencode ~/.config/opencode.failed-$(date +%Y%m%d-%H%M%S)
mv ~/.config/opencode.backup-YYYYMMDD-HHMMSS ~/.config/opencode
```

Replace `YYYYMMDD-HHMMSS` with actual backup suffix.

## Repository layout

```text
.
├── AGENTS.md
├── agents/
├── instructions/
├── opencode.json
├── plugins/
├── skills/
├── opencode-skills-sidebar/
├── scripts/install.sh
└── tui.json
```

## Security notes

- Review `opencode.json`, agent prompts, permissions, and plugin source before use.
- Do not enable integrations you do not use.
- MCP services can execute privileged actions through their own capabilities.
- Use security-testing skills only against systems you own or have written permission to test.

## License

Released under [MIT License](./LICENSE).
