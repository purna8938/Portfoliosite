#!/bin/bash
# Script to set up branch protection rules via GitHub API
# Usage: ./setup-branch-protection.sh <owner> <repo> <github_token>

set -e

OWNER="${1}"
REPO="${2}"
TOKEN="${3}"

if [ -z "$OWNER" ] || [ -z "$REPO" ] || [ -z "$TOKEN" ]; then
    echo "Usage: $0 <owner> <repo> <github_token>"
    echo "Example: $0 myusername pons-portfolio ghp_xxxxxxxxxxxx"
    exit 1
fi

API_BASE="https://api.github.com/repos/${OWNER}/${REPO}"

echo "Setting up branch protection for ${OWNER}/${REPO}..."

# Function to set branch protection
set_branch_protection() {
    local BRANCH="$1"
    local CONTEXTS="$2"
    local ENFORCE_ADMINS="$3"
    local REVIEW_COUNT="$4"
    local DISMISS_STALE="$5"

    echo "Configuring protection for branch: $BRANCH"

    curl -X PUT \
        -H "Authorization: token ${TOKEN}" \
        -H "Accept: application/vnd.github.v3+json" \
        "${API_BASE}/branches/${BRANCH}/protection" \
        -d "{
            \"required_status_checks\": {
                \"strict\": true,
                \"contexts\": ${CONTEXTS}
            },
            \"enforce_admins\": ${ENFORCE_ADMINS},
            \"required_pull_request_reviews\": {
                \"required_approving_review_count\": ${REVIEW_COUNT},
                \"dismiss_stale_reviews\": ${DISMISS_STALE},
                \"require_code_owner_reviews\": false
            },
            \"restrictions\": null,
            \"allow_force_pushes\": false,
            \"allow_deletions\": false,
            \"required_conversation_resolution\": true
        }" \
        -s -o /dev/null -w "%{http_code}" | {
            read code
            if [ "$code" -eq 200 ] || [ "$code" -eq 201 ]; then
                echo "✅ Successfully protected branch: $BRANCH"
            else
                echo "❌ Failed to protect branch: $BRANCH (HTTP $code)"
            fi
        }
}

# Protect main branch - strict
set_branch_protection "main" '["Build & Test", "Code Quality"]' "true" "1" "true"

# Protect development branch
set_branch_protection "development" '["Build & Test"]' "false" "1" "true"

echo ""
echo "Branch protection setup complete!"
echo "Verify at: https://github.com/${OWNER}/${REPO}/settings/branches"