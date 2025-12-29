#!/bin/bash
set -e

# Load env
if [ -f .env ]; then
    source .env
else
    echo ".env not found!"
    exit 1
fi

IFS=',' read -ra ACC_ARRAY <<< "$GIT_ACCOUNTS"
IFS=',' read -ra SSH_ARRAY <<< "$GIT_SSH_HOSTS"

echo "Available Git accounts:"
for i in "${!ACC_ARRAY[@]}"; do
    NAME=$(echo "${ACC_ARRAY[$i]}" | cut -d '|' -f1)
    EMAIL=$(echo "${ACC_ARRAY[$i]}" | cut -d '|' -f2)
    echo "$((i+1))) $NAME <$EMAIL>"
done

read -p "Choose acc by id: " id
INDEX=$((id-1))

if [[ $INDEX -lt 0 || $INDEX -ge ${#ACC_ARRAY[@]} ]]; then
    echo "Invalid selection"
    exit 1
fi

NAME=$(echo "${ACC_ARRAY[$INDEX]}" | cut -d '|' -f1)
EMAIL=$(echo "${ACC_ARRAY[$INDEX]}" | cut -d '|' -f2)
SSH_HOST="${SSH_ARRAY[$INDEX]}"

git config user.name "$NAME"
git config user.email "$EMAIL"

echo "Switched to $NAME <$EMAIL>"

read -p "Enter branch (default: $GIT_BRANCH): " branch
branch=${branch:-$GIT_BRANCH}

# 🔑 Force correct SSH remote
REMOTE_URL=$(git remote get-url origin)

if [[ "$REMOTE_URL" == https://github.com/* ]]; then
    REPO_PATH="${REMOTE_URL#https://github.com/}"
    git remote set-url origin git@"$SSH_HOST":"$REPO_PATH"
elif [[ "$REMOTE_URL" == git@github.com:* ]]; then
    REPO_PATH="${REMOTE_URL#git@github.com:}"
    git remote set-url origin git@"$SSH_HOST":"$REPO_PATH"
fi

echo "Using SSH host: $SSH_HOST"

git add .

if git diff --cached --quiet; then
    echo "Nothing to commit."
else
    read -p "Enter commit message (default: 'Update code'): " msg
    msg=${msg:-"Update code"}
    git commit -m "$msg"
fi

echo "Pushing to $branch ..."
git push origin "$branch"

echo "✅ Successfully pushed as $NAME on branch '$branch'"
