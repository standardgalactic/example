#!/usr/bin/env bash
set -euo pipefail

cd "$HOME/flyxion-notebooks"

OWNER=standardgalactic
REPO=flyxion-notebooks
REMOTE="git@github.com:$OWNER/$REPO.git"
DESCRIPTION='𝘊𝘰𝘮𝘱𝘶𝘵𝘢𝘵𝘪𝘰𝘯𝘢𝘭 𝘌𝘹𝘱𝘭𝘰𝘳𝘢𝘵𝘪𝘰𝘯𝘴'

# Verify required tools.
for cmd in git gh python3; do
    command -v "$cmd" >/dev/null || {
        echo "Missing $cmd" >&2
        exit 1
    }
done

gh auth status

# Verify required project files.
for f in \
    README.md \
    index.html \
    notebooks.json \
    authors.json \
    review.json \
    .gitignore \
    data/flyxion-notebooks.json \
    scripts/build-index.py
do
    [[ -f "$f" ]] || {
        echo "Missing $f" >&2
        exit 1
    }
done

# Initialize Git if necessary.
if [[ ! -e .git ]]; then
    if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        echo 'Refusing to initialize inside another repository.' >&2
        exit 1
    fi

    git init -b main
fi

[[ $(git branch --show-current) == main ]] || {
    echo 'Expected main branch; switch manually.' >&2
    exit 1
}

git diff --cached --quiet || {
    echo 'Index already contains staged changes.' >&2
    exit 1
}

git var GIT_AUTHOR_IDENT >/dev/null
git var GIT_COMMITTER_IDENT >/dev/null

# Ensure private and temporary files are excluded.
for pattern in \
    '/cache/' \
    '/reports/' \
    '/review.html' \
    '*.bak' \
    '*.tmp' \
    '__pycache__/'
do
    grep -Fxq -- "$pattern" .gitignore ||
        printf '%s\n' "$pattern" >> .gitignore
done

# Refuse to proceed if temporary data is already tracked.
if [[ -n "$(git ls-files -- cache/ reports/ review.html)" ]]; then
    echo 'Temporary or private files are already tracked.' >&2
    echo 'Inspect git ls-files before proceeding.' >&2
    exit 1
fi

# Verify that the catalogue can be regenerated.
python3 scripts/build-index.py

# Check publishable files for excessive size.
while IFS= read -r -d '' f; do
    if (( $(stat -c %s "$f") >= 104857600 )); then
        echo "File exceeds GitHub's file limit: $f" >&2
        exit 1
    fi
done < <(
    find scripts data -type f -print0
    printf '%s\0' \
        README.md index.html notebooks.json \
        authors.json review.json .gitignore
)

# Verify existing remote configuration.
if git remote get-url origin >/dev/null 2>&1; then
    case "$(git remote get-url origin)" in
        "$REMOTE"|\
        "https://github.com/$OWNER/$REPO"|\
        "https://github.com/$OWNER/$REPO.git")
            ;;
        *)
            echo 'Unexpected origin; refusing to replace it.' >&2
            exit 1
            ;;
    esac
fi

# Create the public repository.
if gh repo view "$OWNER/$REPO" --json name >/dev/null 2>&1; then
    echo 'Remote repository already exists; preserving it.'
else
    gh repo create "$OWNER/$REPO" \
        --public \
        --description "$DESCRIPTION"
fi

if git remote get-url origin >/dev/null 2>&1; then
    git remote set-url origin "$REMOTE"
else
    git remote add origin "$REMOTE"
fi

# Protect existing remote history.
git fetch origin

if git show-ref --verify --quiet refs/remotes/origin/main; then
    if ! git rev-parse --verify HEAD >/dev/null 2>&1 ||
       ! git merge-base --is-ancestor origin/main HEAD; then
        echo 'Remote main contains unrelated history.' >&2
        echo 'Reconcile manually before proceeding.' >&2
        exit 1
    fi
fi

# Commit helper.
commit_files() {
    local message=$1
    shift

    git add -- "$@"

    if ! git diff --cached --quiet; then
        git commit -m "$message"
    fi
}

# Commit 1: repository infrastructure.
commit_files \
    'Initialize computational notebook catalogue' \
    .gitignore

# Commit 2: MIT license.
if [[ ! -e LICENSE ]]; then
    gh api /licenses/mit --jq .body |
        sed \
            -e "s/\[year\]/$(date +%Y)/g" \
            -e 's/\[fullname\]/Flyxion/g' \
        > LICENSE.tmp

    [[ -s LICENSE.tmp ]] || {
        echo 'Could not retrieve MIT license.' >&2
        exit 1
    }

    mv LICENSE.tmp LICENSE
fi

commit_files \
    'Add MIT license' \
    LICENSE

# Commit 3: discovery and generation infrastructure.
commit_files \
    'Add notebook discovery and catalogue generation tools' \
    scripts/

# Commit 4: source-derived metadata.
commit_files \
    'Add deduplicated notebook inventory and author identities' \
    authors.json \
    data/

# Commit 5: editorial decisions.
commit_files \
    'Record notebook attribution and thematic curation' \
    review.json

# Commit 6: machine-readable public catalogue.
commit_files \
    'Publish machine-readable notebook catalogue' \
    notebooks.json

# Commit 7: static website.
touch .nojekyll

commit_files \
    'Add interactive computational notebook catalogue' \
    index.html \
    .nojekyll

# Commit 8: documentation.
commit_files \
    'Document project methodology and thematic notebook collection' \
    README.md

# Verify no excluded files have entered the index.
if [[ -n "$(git ls-files -- cache/ reports/ review.html)" ]]; then
    echo 'Unexpected tracked cache or private files.' >&2
    exit 1
fi

# Publish.
git push -u origin main

# Enable GitHub Pages.
if gh api "repos/$OWNER/$REPO/pages" >/dev/null 2>&1; then
    gh api --method PUT "repos/$OWNER/$REPO/pages" \
        -f 'source[branch]=main' \
        -f 'source[path]=/' \
        -f build_type=legacy
else
    gh api --method POST "repos/$OWNER/$REPO/pages" \
        -f 'source[branch]=main' \
        -f 'source[path]=/' \
        -f build_type=legacy
fi

# Add repository topics.
gh repo edit "$OWNER/$REPO" \
    --add-topic jupyter-notebooks \
    --add-topic computational-mathematics \
    --add-topic scientific-computing \
    --add-topic computational-physics \
    --add-topic research \
    --add-topic python \
    --add-topic notebook-catalogue

# Set repository website.
gh repo edit "$OWNER/$REPO" \
    --homepage "https://$OWNER.github.io/$REPO/"

printf '\nRepository: https://github.com/%s/%s\n' "$OWNER" "$REPO"
printf 'Pages: https://%s.github.io/%s/\n\n' "$OWNER" "$REPO"

git log --oneline -8

printf '\nRepository storage:\n'
du -sh .git

printf '\nWorking tree status:\n'
git status --short
