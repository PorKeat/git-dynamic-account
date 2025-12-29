# Git Dynamic Account Script

A shell script to seamlessly switch between multiple Git accounts (GitHub, GitLab, Bitbucket) on the same machine using SSH authentication.

## Features

- 🔄 Switch between multiple Git accounts dynamically
- 🔐 SSH-based authentication (no password prompts)
- 🚀 Automated commit and push workflow
- 🎯 Support for GitHub, GitLab, and Bitbucket
- ⚙️ Simple `.env` configuration
- 📝 Interactive account selection

## Prerequisites

- Git installed on your system
- SSH client (included in most Unix-based systems)
- Bash shell

## Setup Guide

### 1. Generate SSH Keys for Each Account

Generate a unique SSH key for each Git account you use:

```bash
# GitHub - Personal
ssh-keygen -t ed25519 -C "personal@example.com" -f ~/.ssh/id_ed25519_personal

# GitHub - Work
ssh-keygen -t ed25519 -C "work@example.com" -f ~/.ssh/id_ed25519_work

# GitLab
ssh-keygen -t ed25519 -C "gitlab@example.com" -f ~/.ssh/id_ed25519_gitlab

# Bitbucket
ssh-keygen -t ed25519 -C "bitbucket@example.com" -f ~/.ssh/id_ed25519_bitbucket
```

**Key Options Explained:**
- `-t ed25519`: Modern key type (smaller and faster than RSA)
- `-C`: Email label for reference
- `-f`: File location for this account

Press `Enter` when prompted for passphrase (or set one for extra security).

### 2. Add Keys to SSH Agent

Start the SSH agent and add all your generated keys:

```bash
# Start SSH agent
eval "$(ssh-agent -s)"

# Add all your keys
ssh-add ~/.ssh/id_ed25519_personal
ssh-add ~/.ssh/id_ed25519_work
ssh-add ~/.ssh/id_ed25519_gitlab
ssh-add ~/.ssh/id_ed25519_bitbucket

# Verify all keys are added
ssh-add -l
```

### 3. Add SSH Keys to Your Git Accounts

#### Display Public Keys

```bash
cat ~/.ssh/id_ed25519_personal.pub
cat ~/.ssh/id_ed25519_work.pub
cat ~/.ssh/id_ed25519_gitlab.pub
cat ~/.ssh/id_ed25519_bitbucket.pub
```

Copy the entire output (starts with `ssh-ed25519 AAAA...`).

#### Add to GitHub
1. Go to **Settings** → **SSH and GPG keys** → **New SSH key**
2. Title: "Laptop - Personal" (or descriptive name)
3. Paste key → **Add SSH key**

#### Add to GitLab
1. Go to **Preferences** → **SSH Keys** → **Add key**
2. Title: "Laptop - GitLab"
3. Paste key → **Add key**

#### Add to Bitbucket
1. Go to **Personal settings** → **SSH keys** → **Add key**
2. Label: "Laptop - Bitbucket"
3. Paste key → **Add key**

### 4. Configure SSH Config

Create or edit your SSH config file:

```bash
nano ~/.ssh/config
```

Add the following configuration:

```ssh-config
# GitHub Personal
Host github-personal
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_ed25519_personal
    IdentitiesOnly yes

# GitHub Work
Host github-work
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_ed25519_work
    IdentitiesOnly yes

# GitLab
Host gitlab
    HostName gitlab.com
    User git
    IdentityFile ~/.ssh/id_ed25519_gitlab
    IdentitiesOnly yes

# Bitbucket
Host bitbucket
    HostName bitbucket.org
    User git
    IdentityFile ~/.ssh/id_ed25519_bitbucket
    IdentitiesOnly yes
```

**Important:** SSH host aliases (like `github-personal`) are required for multi-account setups.

### 5. Test SSH Connections

Verify each account is properly configured:

```bash
ssh -T git@github-personal
ssh -T git@github-work
ssh -T git@gitlab
ssh -T git@bitbucket
```

Expected responses:
```
Hi username! You've successfully authenticated
Welcome to GitLab, @username
authenticated via ssh key
```

### 6. Configure `.env` File

Create a `.env` file in your repository folder:

```bash
# Git accounts (format: Name|Email)
GIT_ACCOUNTS="Personal GitHub|personal@example.com,Work GitHub|work@example.com,GitLab|gitlab@example.com,Bitbucket|bitbucket@example.com"

# SSH host aliases in same order
GIT_SSH_HOSTS="github-personal,github-work,gitlab,bitbucket"

# Default branch
GIT_BRANCH="main"
```

**⚠️ Important:** The order of `GIT_ACCOUNTS` must match `GIT_SSH_HOSTS`.

## Usage

### Make the Script Executable

```bash
chmod +x git-dynamic-id.sh
```

### Run the Script

```bash
./git-dynamic-id.sh
```

### Interactive Prompts

The script will guide you through:

```
Available Git Accounts:
1) Personal GitHub <personal@example.com>
2) Work GitHub <work@example.com>
3) GitLab <gitlab@example.com>
4) Bitbucket <bitbucket@example.com>

Select account number: 1
Enter branch name (default: main): 
Enter commit message (default: "Update code"): Add new feature
```

### What the Script Does

1. ✅ Switches commit identity (`user.name` and `user.email`)
2. ✅ Updates remote URL to use the correct SSH host alias
3. ✅ Stages all changes (`git add .`)
4. ✅ Commits with your custom message
5. ✅ Pushes to the selected branch

## Troubleshooting

### Permission Denied (publickey)

If you encounter authentication errors:

```bash
# Check if keys are loaded
ssh-add -l

# Re-add keys if needed
ssh-add ~/.ssh/id_ed25519_personal
```

### Remote URL Issues

Verify your remote URL uses the correct SSH host alias:

```bash
# Check current remote
git remote -v

# Update if needed (the script does this automatically)
git remote set-url origin git@github-personal:username/repo.git
```

### SSH Config Not Working

Ensure your SSH config file has correct permissions:

```bash
chmod 600 ~/.ssh/config
chmod 600 ~/.ssh/id_ed25519_*
chmod 644 ~/.ssh/id_ed25519_*.pub
```

## Example Workflow

```bash
# Clone a repository using SSH alias
git clone git@github-personal:username/my-project.git
cd my-project

# Make changes to your code
# ...

# Run the script
./git-dynamic-id.sh

# Select account, branch, and commit message
# Changes are automatically committed and pushed!
```

## File Structure

```
your-project/
├── .env                    # Account configuration
├── git-dynamic-id.sh      # Main script
├── README.md              # This file
└── ...                    # Your project files
```

## Security Best Practices

- ✅ Never commit your `.env` file (add it to `.gitignore`)
- ✅ Use strong passphrases for SSH keys in shared environments
- ✅ Regularly rotate SSH keys
- ✅ Keep private keys (`id_ed25519_*`) secure and never share them
- ✅ Only share public keys (`id_ed25519_*.pub`)

