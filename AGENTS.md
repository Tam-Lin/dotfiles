# AGENTS.md

## Repository purpose

This is a small [Chezmoi](https://www.chezmoi.io/) source repository for managing a user's home-directory dotfiles. It is not a conventional application repository and is not expected to have build artifacts or dependency manifests.

Chezmoi source names encode the destination layout. Preserve these conventions:

- `dot_` maps to a leading dot: `dot_bashrc` becomes `~/.bashrc`.
- `private_` makes an entry private in the source and, for directories, maps to the corresponding private destination directory.
- Template or platform-specific behavior should use Chezmoi's existing conventions rather than shell-specific copies unless explicitly requested.
- `.chezmoiignore` excludes source-repository-only files from home-directory application. Keep `AGENTS.md` listed there.

## Current contents

- `dot_bashrc`: General Unix Bash initialization, plus a guarded macOS section for Homebrew, iTerm2, 1Password, LM Studio, bash completion, BBEdit, and macOS terminal settings.
- `dot_bash_profile`: General login-shell initialization that loads `~/.bashrc`, plus guarded macOS setup.
- `dot_zshrc`: General Unix Zsh initialization, plus a guarded macOS section for Homebrew, iTerm2, 1Password, LM Studio, Zsh completion, BBEdit, and macOS terminal settings.
- `dot_zprofile`: General Zsh login-shell setup plus guarded macOS setup. Zsh login shells load `.zshrc` themselves when interactive, so `.zprofile` does not source it.
- `private_dot_ssh/id_ecdsa.pub`: A public SSH key. Public keys are not credentials, but verify that a public key is actually intended before moving or renaming it.

The repository has no commits and no remote configured. Do not assume Git history or upstream conventions exist.

## Environment assumptions

- Primary shell: Bash. Zsh is the macOS default and must receive roughly equivalent capabilities.
- Target systems:
  - Several personal macOS machines.
  - Debian and Ubuntu systems.
  - A personal Windows machine, primarily through WSL unless native Windows support is explicitly requested.
- Work-managed machines are out of scope unless a future request explicitly bridges shared settings.
- Keep changes portable; prefer `${HOME}` and detected tool paths over hard-coded users or machine-specific paths.
- macOS integrations include Homebrew, 1Password SSH agent, BBEdit, iTerm2, LM Studio, pyenv, direnv, virtualenvwrapper, and optional user utility scripts.
- Linux integrations should account for Debian and Ubuntu package layouts and `/etc/bash_completion` availability.
- WSL behavior must detect Linux environments and must not assume macOS paths or native Windows executables.
- Every external tool must be optional at runtime. Dotfiles must remain usable when tools or files are absent.

## Bootstrap and installation

- macOS setup may need first-run installation of Homebrew, 1Password, BBEdit, iTerm2, pyenv, direnv, and virtualenvwrapper.
- Prefer Homebrew or existing platform package managers for installation guidance. Do not install packages automatically unless the user explicitly requests setup or implementation.
- Dotfiles should detect whether a tool is installed before changing `PATH`, loading hooks/completion, or exporting integration variables.
- Avoid assuming Homebrew is in `/opt/homebrew/bin` only: detect `brew` or use platform/package-manager conventions.
- On Linux, avoid assuming an Ubuntu-only or Debian-only package layout. Zsh is not part of the Linux bootstrap.
- For WSL, install Linux development tools only and do not configure macOS GUI applications or macOS package paths.
- Keep first-run setup and shell startup behavior separate. Bootstrap scripts or Chezmoi hooks may perform installation, while Bash/Zsh files only configure already-installed tools.
- Chezmoi bootstrap scripts live in `.chezmoiscripts/`:
  - `run_once_before_10-bootstrap.sh.tmpl` installs macOS tools with Homebrew or Linux tools with apt. It does not install Zsh on Linux.
  - `run_after_20-ssh-permissions.sh.tmpl` creates `~/.ssh/authorized_keys` if needed and enforces `700` on `~/.ssh` and `600` on `~/.ssh/authorized_keys` on macOS and Linux/WSL.
  - `run_once_after_90-verify.sh.tmpl` verifies required commands and reports missing tools.
- Bootstrap scripts must remain idempotent and should use `run_once` naming unless the setup must be rechecked on every apply.

## Editing rules

- Make surgical changes. Do not rewrite or clean unrelated configuration.
- Keep Bash compatible with the Bash version available on the target system, and keep Zsh code in native Zsh syntax.
- Use double quotes around paths and variables where interpolation is intentional.
- Guard external commands and file sources with `command -v`, `test -f`, or `test -r`.
- Detect the operating environment rather than assuming hostnames or machine-specific paths:
  - `Darwin` for macOS.
  - Linux, including Debian and Ubuntu, for native Linux and WSL.
  - WSL-specific behavior only when `/proc/version` or another reliable marker proves it is WSL.
- Preserve shell startup semantics:
  - `dot_bash_profile` loads `dot_bashrc`, because it is a Bash login-shell profile.
  - `dot_zprofile` initializes login-shell settings directly. Interactive Zsh normally loads `.zshrc` automatically, so do not source `.zshrc` from `.zprofile`.
  - Interactive setup belongs in `dot_bashrc` or `dot_zshrc`; login-only setup belongs in `dot_bash_profile` or `dot_zprofile`.
- Preserve existing aliases and exported variables unless the request explicitly calls for a change.
- Avoid duplicating initialization across login and interactive files.
- Keep macOS-specific behavior inside a `Darwin`/`uname -s` guard. General Unix behavior must remain usable on Linux and other Unix-like systems.
- Use each shell's native integration and hooks: Bash completion and `direnv hook bash` in Bash; Zsh completion and `direnv hook zsh` in Zsh.
- Do not add hard-coded machine-specific paths unless they are guarded macOS integrations already present in the repository.
- Do not add machine-specific hostnames, usernames, absolute paths, credentials, private keys, or tokens unless the user explicitly requests that and confirms the destination repository is intended to contain them.
- Never commit private keys, private certificates, credential files, API tokens, or secret environment values. Public keys may be committed, but confirm that they are public and intentional.
- Prefer Chezmoi-managed paths and variables over direct references to another dotfile manager or OS-specific location.

## Secrets and SSH keys

- The public SSH key may be stored in Chezmoi under `private_dot_ssh/` or another documented SSH source location.
- Never store private SSH keys, private certificates, credential files, API tokens, passwords, or secret environment values in this repository.
- A public key is safe to include only when it is intentionally public and has been verified as a public key, not a private key or key pair.
- Keep private key material in 1Password, the SSH agent, OS keychain, or an encrypted/secret-management system outside the Chezmoi source repository.
- Do not add secret placeholders that encourage committing real values later.

## Validation

Run the smallest relevant checks after an edit:

```bash
bash -n dot_bash_profile dot_bashrc
```

Zsh syntax and startup behavior should also be checked:

```bash
zsh -n dot_zshrc dot_zprofile
zsh --no-globalrcs --no-rcs -c 'source ./dot_zshrc'
zsh --no-globalrcs --no-rcs -c 'source ./dot_zprofile'
```

For shell startup behavior:

```bash
bash --noprofile --norc -c 'source ./dot_bashrc'
bash --noprofile --norc -c 'source ./dot_bash_profile'
```

If available, use the project-wide lint and Chezmoi checks:

```bash
shellcheck dot_bash_profile dot_bashrc
chezmoi diff
```

Be cautious with `chezmoi apply`: it modifies the real home directory and may change or overwrite user configuration. Prefer `chezmoi diff` unless apply is explicitly requested.

## Automated validation

- Run `bash scripts/validate-dotfiles.sh` before committing shell changes.
- Run `bash scripts/scan-secrets.sh` before committing.
- Install the pre-commit hooks with `pre-commit install` after installing the `pre-commit` package.
- The GitHub Actions workflow in `.github/workflows/validate.yml` runs Bash/Zsh syntax checks, ShellCheck, Chezmoi diff, and Gitleaks.
- Never weaken secret scanning or commit scanner findings that contain real credentials.
