# Git Dynamic Account Script

This guide explains how to switch Git accounts dynamically, commit changes, and push using SSH.

## 1. Generate SSH Keys for Each Account

```bash
# For account 1
ssh-keygen -t rsa -b 4096 -C "example1@example.com" -f ~/.ssh/id_rsa_account1

# For account 2
ssh-keygen -t rsa -b 4096 -C "example2@example.com" -f ~/.ssh/id_rsa_account2

# For account 3 (add as many as you need)
ssh-keygen -t rsa -b 4096 -C "example3@example.com" -f ~/.ssh/id_rsa_account3
```

- Press `Enter` for passphrase (or set one for security)
- `-t rsa`: RSA algorithm, `-b 4096`: 4096-bit key, `-C`: Email label, `-f`: File location
- **Generate keys for all accounts you plan to use**

## 2. Add Keys to SSH Agent

```bash
# Start SSH agent
eval "$(ssh-agent -s)"

# Add all your keys
ssh-add ~/.ssh/id_rsa_account1
ssh-add ~/.ssh/id_rsa_account2
ssh-add ~/.ssh/id_rsa_account3
# Add more keys as needed...

# Verify all keys are added
ssh-add -l
```

## 3. Copy and Add SSH Keys to Git Accounts

### Display Public Keys

```bash
# Display each public key
cat ~/.ssh/id_rsa_account1.pub
cat ~/.ssh/id_rsa_account2.pub
cat ~/.ssh/id_rsa_account3.pub
```

**Copy the entire output** (starts with `ssh-rsa AAAAB3...` and ends with your email).

### Add to GitHub (Repeat for Each Account)

1. **Log in to the GitHub account** you're adding the key to
2. Go to **Settings** → **SSH and GPG keys** → **New SSH key**
3. **Title**: "Laptop - Account 1" (use descriptive names)
4. **Key**: Paste your public key
5. Click **Add SSH key**
6. **Repeat for each GitHub account** with its corresponding key

### Add to GitLab (Repeat for Each Account)

1. **Log in to the GitLab account** you're adding the key to
2. Go to **Preferences** → **SSH Keys**
3. Paste key in **Key** field
4. Add **Title**: "Laptop - Account 2"
5. Click **Add key**
6. **Repeat for each GitLab account** with its corresponding key

### Add to Bitbucket (Repeat for Each Account)

1. **Log in to the Bitbucket account** you're adding the key to
2. Go to **Personal settings** → **SSH keys** → **Add key**
3. Add **Label**: "Laptop - Account 3"
4. Paste key
5. Click **Add key**
6. **Repeat for each Bitbucket account** with its corresponding key

### Test Connection for Each Account

```bash
# Test account 1
ssh -T git@github.com -i ~/.ssh/id_rsa_account1
# Should say: "Hi username1! You've successfully authenticated..."

# Test account 2
ssh -T git@github.com -i ~/.ssh/id_rsa_account2
# Should say: "Hi username2! You've successfully authenticated..."

# Test account 3
ssh -T git@gitlab.com -i ~/.ssh/id_rsa_account3
# Should say: "Welcome to GitLab, @username3!"

# For Bitbucket
ssh -T git@bitbucket.org -i ~/.ssh/id_rsa_account1
# Should say: "authenticated via ssh key"
```

## 4. Configure SSH Config (Test Multiple Accounts)

```bash
nano ~/.ssh/config
```

Add configuration for **all your accounts**:

```
# Account 1 - GitHub Personal
Host github.com-account1
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_rsa_account1
    IdentitiesOnly yes

# Account 2 - GitHub Work
Host github.com-account2
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_rsa_account2
    IdentitiesOnly yes

# Account 3 - GitLab
Host gitlab.com-account3
    HostName gitlab.com
    User git
    IdentityFile ~/.ssh/id_rsa_account3
    IdentitiesOnly yes

# Account 4 - Bitbucket (add more as needed)
Host bitbucket.org-account4
    HostName bitbucket.org
    User git
    IdentityFile ~/.ssh/id_rsa_account4
    IdentitiesOnly yes
```

### Test SSH Config

```bash
# Test each configured host
ssh -T github.com-account1    # Should authenticate as user1
ssh -T github.com-account2    # Should authenticate as user2
ssh -T gitlab.com-account3    # Should authenticate as user3
ssh -T bitbucket.org-account4 # Should authenticate as user4
```

## 5. Configure `.env`

```bash
# Git accounts (format: Name|Email)
# Add ALL accounts you generated keys for, separated by commas
GIT_ACCOUNTS="Personal GitHub|personal@example.com,Work GitHub|work@company.com,GitLab Project|gitlab@example.com,Bitbucket Client|client@agency.com"

# Default branch
GIT_BRANCH="main"
```

**Important:**

- Add **every account** you want to use, separated by commas
- Format: `Name|Email,Name|Email,Name|Email`
- The script will list all these accounts when you run it

## 6. Use the Script

```bash
chmod +x git-dynamic-id.sh
./git-dynamic-id.sh
```

**Interactive Prompts:**

```
Available Git Accounts:
1) Personal GitHub <personal@example.com>
2) Work GitHub <work@company.com>
3) GitLab Project <gitlab@example.com>
4) Bitbucket Client <client@agency.com>

Select account number: 1
Enter branch name (default: main):
Enter commit message (default: "Update code"):
```

**The script automatically:**

- Switches Git account (`user.name` and `user.email`)
- Stages changes (`git add .`)
- Commits with your message
- Pushes to selected branch

## Troubleshooting

**Permission denied:**

```bash
ssh-add ~/.ssh/id_rsa_account1
```

**Check which account is active:**

```bash
git config user.name
git config user.email
```

**Test specific key:**

```bash
ssh -T git@github.com -i ~/.ssh/id_rsa_account1 -v
```

**Fix key permissions:**

```bash
chmod 600 ~/.ssh/id_rsa_account*
chmod 644 ~/.ssh/id_rsa_account*.pub
```

**List all added keys:**

```bash
ssh-add -l
```

---

**Tips:**

- Generate and configure **as many accounts as you need**
- Test each account separately before using the script
- Never share private keys (files without `.pub`)
- Use passphrases for work/production keys
- Keep `.ssh` directory backed up securely
