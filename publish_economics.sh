#!/usr/bin/env bash
set -euo pipefail
cd "$HOME/economics"
OWNER=standardgalactic
REPO=economics
REMOTE="git@github.com:$OWNER/$REPO.git"
DESCRIPTION='𝘛𝘩𝘰𝘶𝘨𝘩𝘵 𝘌𝘹𝘱𝘦𝘳𝘪𝘮𝘦𝘯𝘵𝘴'
TRACK=How_AI_Dissolves_Industrial_Boundaries
for cmd in git gh; do command -v "$cmd" >/dev/null || { echo "Missing $cmd" >&2; exit 1; }; done
gh auth status
for f in README.md commercial-light-cones.tex commercial-light-cones.pdf "$TRACK.mp3" "$TRACK.txt" "$TRACK.vtt" index.html; do
  [[ -f "$f" ]] || { echo "Missing $f" >&2; exit 1; }
  if (( $(stat -c %s "$f") >= 104857600 )); then echo "File exceeds GitHub's ordinary Git file limit: $f" >&2; exit 1; fi
done
if [[ ! -e .git ]]; then
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then echo 'Refusing to initialize inside another repository.' >&2; exit 1; fi
  git init -b main
fi
[[ $(git branch --show-current) == main ]] || { echo 'Expected main branch; switch manually.' >&2; exit 1; }
git diff --cached --quiet || { echo 'Index already contains staged changes; commit or unstage them first.' >&2; exit 1; }
git var GIT_AUTHOR_IDENT >/dev/null
git var GIT_COMMITTER_IDENT >/dev/null
if git remote get-url origin >/dev/null 2>&1; then
  case "$(git remote get-url origin)" in "$REMOTE"|"https://github.com/$OWNER/$REPO"|"https://github.com/$OWNER/$REPO.git") ;; *) echo 'Unexpected origin; refusing to replace it.' >&2; exit 1;; esac
fi
if gh repo view "$OWNER/$REPO" --json name >/dev/null 2>&1; then
  echo 'Remote repository already exists; preserving it.'
else
  gh repo create "$OWNER/$REPO" --public --description "$DESCRIPTION"
fi
if git remote get-url origin >/dev/null 2>&1; then git remote set-url origin "$REMOTE"; else git remote add origin "$REMOTE"; fi
# Refuse to overwrite unrelated remote history.
git fetch origin
if git show-ref --verify --quiet refs/remotes/origin/main; then
  git merge-base --is-ancestor origin/main HEAD || { echo 'Remote main is not an ancestor of local HEAD; reconcile manually.' >&2; exit 1; }
fi
commit_files() {
  local message=$1; shift
  git add -- "$@"
  if ! git diff --cached --quiet; then git commit -m "$message"; fi
}
commit_files 'Initialize economics repository' README.md
if [[ ! -e LICENSE ]]; then
  gh api /licenses/mit --jq .body | sed -e "s/\[year\]/$(date +%Y)/g" -e 's/\[fullname\]/Flyxion/g' > LICENSE.tmp
  [[ -s LICENSE.tmp ]] || { echo 'Could not retrieve MIT license.' >&2; exit 1; }
  mv LICENSE.tmp LICENSE
fi
commit_files 'Add MIT license' LICENSE
commit_files 'Add Commercial Light Cones manuscript' commercial-light-cones.tex commercial-light-cones.pdf
commit_files 'Add accompanying audio lecture' "$TRACK.mp3"
commit_files 'Add lecture transcript and synchronized subtitles' "$TRACK.txt" "$TRACK.vtt"
commit_files 'Add Polygon Shift audio visualizer' index.html
git push -u origin main
# Enable Pages after the branch exists remotely.
if gh api "repos/$OWNER/$REPO/pages" >/dev/null 2>&1; then
  gh api --method PUT "repos/$OWNER/$REPO/pages" -f 'source[branch]=main' -f 'source[path]=/' -f build_type=legacy
else
  gh api --method POST "repos/$OWNER/$REPO/pages" -f 'source[branch]=main' -f 'source[path]=/' -f build_type=legacy
fi
printf '\nRepository: https://github.com/%s/%s\nPages: https://%s.github.io/%s/\n' "$OWNER" "$REPO" "$OWNER" "$REPO"
git log --oneline -6

