set -e

# Get the full docs path.
full_input_path="$(pwd)/$DOCS_PATH"

# Action should have cloned the gh-pages to a subdirectory.
cd gh-pages

# When running on CI we need to configure github before we commit.
if [ -n "${CI:-}" ]; then
  git config --local user.email "github-actions[bot]@users.noreply.github.com"
  git config --local user.name "github-actions[bot]"
fi

out_pathspec=":(literal)$OUT_PATH"
existing_docs=$(git ls-files -- "$out_pathspec")

if [ -n "$existing_docs" ]; then
  echo "There are existing docs; removing them."
  git rm -r -- "$out_pathspec"
else
  echo "There are no existing docs; skipping removal."
fi

mkdir -p "$OUT_PATH"

# Copy the new docs. We copy with /. instead of /* to ensure hidden files are
# copied as well.
cp -R "$full_input_path"/. "$OUT_PATH"/

git add -- "$out_pathspec"

if git diff --cached --quiet; then
  echo "Docs are unchanged; skipping publish."
  exit 0
fi

git commit -m "chore: Updating docs for $OUT_PATH"

# Update the local copy in case there have been any interim changes.

git config pull.rebase false # merge

head_sha=""

set +e

# Handle the possibility of concurrent doc updates by pulling in any new changes.
while true; do

  git pull origin "$PAGES_BRANCH" --no-edit # should accept the default message
  after_pull_sha=$(git rev-parse HEAD)

  # The first time this runs the head_sha will be empty and they will not match.
  # If the push fails, then we pull again, and if the SHA does not change, then
  # the push will not succeed.
  if [ "$head_sha" == "$after_pull_sha" ]; then
    echo "Failed to get changes. Could not publish docs."
    exit 1
  fi

  head_sha=$after_pull_sha

  if git push; then
    break
  fi

  echo "Push failed, trying again."
done

set -e
