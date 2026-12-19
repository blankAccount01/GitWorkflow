#!/usr/bin/env bash
set -e

RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
CLEAR='\033[0m'

FAILED=0

printf "%b\n" "Running pre-commit checks!"

if git diff --cached --name-only | grep -qE '(^|/)\.env(\.|$)'; then
    printf "%b\n" "${RED} .env file detected${CLEAR}"
    printf "%b\n" "${YELLOW} Please remove .env from your commit and add it to your gitignore${CLEAR}"
    FAILED=1
fi

ADDED_LINES=$(git diff --cached -U0 | grep -E '^\+[^+]' || true)

if printf "%s\n" "$ADDED_LINES" | grep -qE '(API_KEY|SECRET_KEY|AWS_SECRET|ghp_[a-zA-Z0-9]{10,}|sk-[a-zA-Z0-9]{10,})'; then
    printf "%b\n" "${RED}Check to see if API key is being commited${CLEAR}"
    printf "%b\n" "${YELLOW} Flagged information:${CLEAR}"
    printf "%s\n" "$ADDED_LINES" | grep -E '(API_KEY|SECRET_KEY|AWS_SECRET|ghp_[a-zA-Z0-9]{10,}|sk-[a-zA-Z0-9]{10,})'
    FAILED=1
fi

if printf "%s\n" "$ADDED_LINES" | grep -qE 'console\.log\(|debugger;|print\("DEBUG"\)'; then
    printf "%b\n" "${RED} Cleanup debug lines ${CLEAR}"
    printf "%b\n" "${YELLOW} Flagged information:${CLEAR}"
    printf "%s\n" "$ADDED_LINES" | grep -E 'console\.log\(|debugger;|print\("DEBUG"\)'
    FAILED=1
fi

MAX_SIZE_KB=10240
LARGE_FLAG=0

for file in $(git diff --cached --name-only --diff-filter=ACM); do
    if [ -f "$file" ]; then
        FILE_SIZE_KB=$(du -k "$file" | cut -f1)
        if [ "$FILE_SIZE_KB" -gt "$MAX_SIZE_KB" ]; then
            if [ "$LARGE_FLAG" -eq 0 ]; then
                printf "%b\n" "${RED} Check for unintended commited binaries ${CLEAR}"
                LARGE_FLAG=1
            fi
            printf "%b\n" "${YELLOW}Flagged file:${CLEAR} $file (${FILE_SIZE_KB}KB)"
            FAILED=1
        fi
    fi
done

if printf "%s\n" "$ADDED_LINES" | grep -qE 'BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY'; then
    printf "%b\n" "${RED} Private key block detected${CLEAR}"
    FAILED=1
fi

if [ "$FAILED" -eq 1 ]; then
    exit 1
fi

printf "%b\n" "${GREEN} ALL passed${CLEAR}"
