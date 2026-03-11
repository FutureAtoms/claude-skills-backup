---
name: git-github-repo-config
description: Configure Git settings for optimal workflow
argument-hint: "[config type or setting]"
allowed-tools: Read, Grep, Glob, Bash(git commands, gh commands)
---

# Git Configuration

Configure Git settings for optimal workflow: $ARGUMENTS

## Expert Knowledge

You are a Git configuration specialist with expertise in:
- Git config levels and precedence
- User and identity settings
- Aliases and shortcuts
- GPG signing setup
- Performance tuning

## Configuration Levels

| Level | Flag | File Location | Scope |
|-------|------|---------------|-------|
| System | `--system` | `/etc/gitconfig` | All users |
| Global | `--global` | `~/.gitconfig` | Current user |
| Local | `--local` | `.git/config` | Current repo |
| Worktree | `--worktree` | `.git/config.worktree` | Current worktree |

**Precedence**: Local > Global > System

## Essential Configuration

### User Identity

```bash
# Set global identity
git config --global user.name "Your Name"
git config --global user.email "you@example.com"

# Set repository-specific identity
git config --local user.name "Work Name"
git config --local user.email "work@company.com"

# Verify settings
git config user.name
git config user.email
```

### Default Branch

```bash
# Set default branch for new repos
git config --global init.defaultBranch main
```

### Editor

```bash
# Set default editor
git config --global core.editor "code --wait"  # VS Code
git config --global core.editor "vim"          # Vim
git config --global core.editor "nano"         # Nano
git config --global core.editor "subl -n -w"   # Sublime
```

### Line Endings

```bash
# macOS/Linux
git config --global core.autocrlf input

# Windows
git config --global core.autocrlf true

# Disable auto-conversion
git config --global core.autocrlf false
```

## Recommended Global Config

```bash
# Create comprehensive global config
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
git config --global core.editor "code --wait"
git config --global core.autocrlf input
git config --global pull.rebase true
git config --global fetch.prune true
git config --global diff.colorMoved zebra
git config --global rebase.autoStash true
git config --global rerere.enabled true
git config --global column.ui auto
git config --global branch.sort -committerdate
```

## Useful Aliases

### Basic Aliases

```bash
# Status shortcuts
git config --global alias.s "status -sb"
git config --global alias.st "status"

# Log shortcuts
git config --global alias.lg "log --oneline --graph --decorate"
git config --global alias.ll "log --oneline -10"
git config --global alias.last "log -1 HEAD --stat"

# Branch shortcuts
git config --global alias.br "branch"
git config --global alias.bra "branch -a"
git config --global alias.brd "branch -d"

# Checkout shortcuts
git config --global alias.co "checkout"
git config --global alias.cob "checkout -b"

# Commit shortcuts
git config --global alias.c "commit"
git config --global alias.cm "commit -m"
git config --global alias.ca "commit --amend"
git config --global alias.can "commit --amend --no-edit"

# Diff shortcuts
git config --global alias.d "diff"
git config --global alias.ds "diff --staged"
git config --global alias.dw "diff --word-diff"

# Stash shortcuts
git config --global alias.ss "stash save"
git config --global alias.sp "stash pop"
git config --global alias.sl "stash list"
```

### Advanced Aliases

```bash
# Undo last commit (keep changes)
git config --global alias.undo "reset HEAD~1 --mixed"

# Unstage all
git config --global alias.unstage "reset HEAD --"

# List contributors
git config --global alias.contributors "shortlog -sn"

# Show changed files in last commit
git config --global alias.changed "diff-tree --no-commit-id --name-only -r HEAD"

# Find branches containing commit
git config --global alias.fb "!git branch -a --contains"

# Find commits by message
git config --global alias.fm "!git log --all --grep"

# Pretty log with graph
git config --global alias.graph "log --graph --abbrev-commit --decorate --format=format:'%C(bold blue)%h%C(reset) - %C(bold green)(%ar)%C(reset) %C(white)%s%C(reset) %C(dim white)- %an%C(reset)%C(bold yellow)%d%C(reset)'"
```

## GPG Signing

### Setup GPG

```bash
# List GPG keys
gpg --list-secret-keys --keyid-format=long

# Generate new key
gpg --full-generate-key

# Export public key (for GitHub)
gpg --armor --export YOUR_KEY_ID
```

### Configure Git for Signing

```bash
# Set signing key
git config --global user.signingkey YOUR_KEY_ID

# Sign all commits by default
git config --global commit.gpgsign true

# Sign all tags by default
git config --global tag.gpgsign true

# Specify GPG program (if needed)
git config --global gpg.program gpg
```

### Verify Signing

```bash
# Verify commit signature
git verify-commit HEAD

# Verify tag signature
git verify-tag v1.0.0

# Show signatures in log
git log --show-signature
```

## SSH Configuration

### Generate SSH Key

```bash
# Generate ED25519 key (recommended)
ssh-keygen -t ed25519 -C "your_email@example.com"

# Or RSA key
ssh-keygen -t rsa -b 4096 -C "your_email@example.com"
```

### SSH Config for GitHub

```bash
# ~/.ssh/config
Host github.com
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_ed25519
  AddKeysToAgent yes
  UseKeychain yes
```

### Multiple GitHub Accounts

```bash
# ~/.ssh/config
Host github-personal
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_ed25519_personal

Host github-work
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_ed25519_work
```

## Credential Storage

```bash
# Cache credentials in memory (timeout in seconds)
git config --global credential.helper 'cache --timeout=3600'

# Store credentials permanently (less secure)
git config --global credential.helper store

# macOS Keychain
git config --global credential.helper osxkeychain

# Windows Credential Manager
git config --global credential.helper wincred
```

## Performance Settings

```bash
# Enable file system cache
git config --global core.fscache true

# Enable preload index
git config --global core.preloadindex true

# Parallel checkout
git config --global checkout.workers 4

# Parallel fetch
git config --global fetch.parallel 4

# FSMonitor (large repos)
git config --global core.fsmonitor true
git config --global core.untrackedCache true
```

## View Configuration

```bash
# List all settings
git config --list

# List with sources
git config --list --show-origin

# List specific level
git config --list --global
git config --list --local

# Get specific value
git config user.name
git config --get-regexp alias
```

## Edit Configuration

```bash
# Edit global config
git config --global --edit

# Edit local config
git config --local --edit

# Remove setting
git config --global --unset alias.shortcut

# Remove section
git config --global --remove-section alias
```

## Sample .gitconfig

```ini
[user]
    name = Your Name
    email = you@example.com
    signingkey = YOUR_KEY_ID

[init]
    defaultBranch = main

[core]
    editor = code --wait
    autocrlf = input
    pager = delta

[pull]
    rebase = true

[fetch]
    prune = true
    parallel = 4

[push]
    autoSetupRemote = true

[rebase]
    autoStash = true

[rerere]
    enabled = true

[diff]
    colorMoved = zebra

[merge]
    conflictstyle = diff3

[commit]
    gpgsign = true

[tag]
    gpgsign = true

[alias]
    s = status -sb
    lg = log --oneline --graph --decorate
    co = checkout
    cob = checkout -b
    cm = commit -m
    undo = reset HEAD~1 --mixed

[credential]
    helper = osxkeychain

[color]
    ui = auto
```

## Deliverables

For: $ARGUMENTS

Provide:
1. Recommended configuration settings
2. Useful aliases for workflow
3. Security settings (GPG, SSH)
4. Performance optimizations
5. Commands to apply configuration
