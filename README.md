# Personal Dotfiles

This repository uses [Chezmoi](https://www.chezmoi.io/) to manage personal Bash and Zsh configuration across macOS, Debian/Ubuntu Linux, and Windows through WSL.

## Supported environments

- Several personal macOS systems
- Debian and Ubuntu systems
- Windows using WSL
- Bash as the primary shell
- Zsh on macOS, including the macOS default interactive shell
- Work-managed systems are outside this repository's scope

## Files

Chezmoi source names map to files in the home directory:

- `dot_bashrc` -> `~/.bashrc`
- `dot_bash_profile` -> `~/.bash_profile`
- `dot_zshrc` -> `~/.zshrc`
- `dot_zprofile` -> `~/.zprofile`
- `private_dot_ssh/` -> `~/.ssh/` with private source-directory permissions
- `AGENTS.md` is repository-only and excluded by `.chezmoiignore`

The interactive and login-shell files are kept separate:

- Bash interactive configuration is in `dot_bashrc`.
- Bash login configuration is in `dot_bash_profile`.
- Zsh interactive configuration is in `dot_zshrc`.
- Zsh login configuration is in `dot_zprofile`.

## Initial setup

Install Chezmoi, initialize this repository, and preview the changes before applying them:

```bash
sh -c "$(curl -fsLS https://get.chezmoi.io)"
chezmoi init <github-user>/<repository>
chezmoi diff
```

Do not apply on a new machine until the preview is reviewed:

```bash
chezmoi apply
```

Bootstrap scripts under `.chezmoiscripts/` run in Chezmoi script order:

- `run_once_before_10-bootstrap.sh.tmpl` installs platform tools.
- `run_after_20-ssh-permissions.sh.tmpl` creates `~/.ssh` and `~/.ssh/authorized_keys`, then sets permissions to `700` and `600`.
- `run_once_after_90-verify.sh.tmpl` verifies required commands and SSH permissions.

### macOS

The bootstrap installs Homebrew when absent, then installs Bash, Zsh, direnv, pyenv, ShellCheck, curl, Python, and other selected formulae. It also installs selected macOS applications and casks.

The interactive files detect macOS tools before exporting paths or loading integrations. macOS integrations include Homebrew, iTerm2, 1Password SSH, BBEdit, LM Studio, pyenv, and direnv.

### Debian, Ubuntu, and WSL

The bootstrap uses `apt-get` when available to install Bash development and validation tools. It does not install Zsh on Linux.

WSL is detected as Linux and skips macOS-only package managers and GUI applications.

## SSH

Only public SSH key material belongs in this repository. Private keys, certificates, tokens, passwords, credential files, and secret environment values must remain outside Chezmoi.

The public key in `private_dot_ssh/` is managed as a public SSH artifact. Private key material should use 1Password, the SSH agent, or another external secret-management system.

Chezmoi setup enforces these SSH permissions:

- `~/.ssh`: `700`
- `~/.ssh/authorized_keys`: `600`

## Validation

Run the repository checks before committing:

```bash
bash scripts/validate-dotfiles.sh
bash scripts/scan-secrets.sh
```

Install local pre-commit hooks:

```bash
python3 -m pip install --user pre-commit
pre-commit install
```

GitHub Actions validates shell syntax, ShellCheck, Chezmoi rendering, and secrets with Gitleaks.

## Applying changes

Preview changes first:

```bash
chezmoi diff
```

Apply only after reviewing the diff:

```bash
chezmoi apply
```
