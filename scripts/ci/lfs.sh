#!/usr/bin/env bash
# Sourced by Spindle jobs. Only send credentials to our LFS host.
git lfs install --local --skip-smudge
# Expand the password only when Git calls the helper, not when writing .git/config.
# shellcheck disable=SC2016
git config --local credential.https://lfs.computer.galaiko.rocks.helper \
  '!f() { if [ "$1" = get ]; then printf "username=website\npassword=%s\n" "$LFS_PASSWORD"; fi; }; f'
