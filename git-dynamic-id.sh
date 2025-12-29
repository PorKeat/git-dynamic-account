#!/bin/bash

if [ -f .env ]; then
    source .env
else
    echo ".env not found!"
    exit 1
fi


IFS=',' read -ra ACC_ARRAY <<< "$GIT_ACCOUNTS"

echo "Available Git accounts:"
for i in "${!ACC_ARRAY[@]}"; do
    NAME=$(echo "${ACC_ARRAY[$i]}" | cut -d '|' -f1)
    EMAIL=$(echo "${ACC_ARRAY[$i]}" | cut -d '|' -f2)
    echo "$((i+1))) $NAME <$EMAIL>"
done

read -p "Choose acc by id: " id
INDEX=$((id-1))

if [[ $INDEX -ge 0 && $INDEX -lt ${#ACC_ARRAY[@]} ]]; then
    NAME=$(echo "${ACC_ARRAY[$INDEX]}" | cut -d '|' -f1)
    EMAIL=$(echo "${ACC_ARRAY[$INDEX]}" | cut -d '|' -f2)
    git config user.name "$NAME"
    git config user.email "$EMAIL"
    echo "Switched to $NAME <$EMAIL>"
else
    echo "Invalid selection. Exiting."
    exit 1
fi

read -p "Enter branch (default: $GIT_BRANCH): " branch
branch=${branch:-$GIT_BRANCH}


git add .

read -p "Enter commit message (default: 'Update code'): " msg
msg=${msg:-"Update code"}

git commit -m "$msg"
git push origin "$branch"

echo "Changes committed and pushed as $NAME on branch '$branch'."
