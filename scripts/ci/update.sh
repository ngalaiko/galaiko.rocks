#!/usr/bin/env bash
set -euo pipefail
. scripts/ci/lfs.sh

umask 077
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
printf '%s' "$SITE_WRITER_KEY_B64" | base64 -d > "$dir/key"
unset SITE_WRITER_KEY_B64
printf '%s\n' 'tangled.org ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAII2UShEm/FFPmYZUizaPnIqOJuynoCQpcLhl5PPHd02n' > "$dir/known_hosts"
export GIT_SSH_COMMAND="ssh -F /dev/null -i $dir/key -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=$dir/known_hosts"

uv run --with python-slugify python scripts/update/test_ledger.py
uv run scripts/update/letterboxd.py
uv run scripts/update/discogs.py --token "$DISCOGS_API_KEY"
unset DISCOGS_API_KEY

# Never put the private ledger in the website checkout or Fly build context.
git clone --depth 1 --branch master "git@tangled.org:$FINANCE_REPO_DID" "$dir/finance"
uv run scripts/update/ledger.py --file "$dir/finance/main.ledger"

git add -A -- assets/movies assets/records assets/places
if git diff --cached --quiet; then
  echo "Website data is current"
  exit 0
fi
git -c user.name=robot.galaiko.rocks -c user.email=robot@galaiko.rocks \
  -c gpg.format=ssh -c user.signingkey="$dir/key" commit -S -m 'Update movies, records and places'
git remote set-url --push origin "git@tangled.org:$TANGLED_REPO_REPO_DID"
git push origin HEAD:refs/heads/master
