# galaiko.rocks

my website. builds with make, runs on [fly][].

## source and media

[Tangled](https://tangled.org/galaiko.rocks/galaiko.rocks) is canonical.
GitHub mirrors branches and tags. Git LFS uses private Rudolfs storage.
For a source-only clone, set `GIT_LFS_SKIP_SMUDGE=1`. To build, install
Git LFS and run `git lfs pull` with the credentials from Strongbox.
Upload new objects with `git lfs push tangled master` before pushing with jj.

## requirements

- [uv](https://docs.astral.sh/uv)
- [bash](https://www.gnu.org/software/bash/)
- [make](https://www.gnu.org/software/make/)
- [sed](https://www.gnu.org/software/sed/)
- [jq](https://github.com/jqlang/jq)
- [yq](https://github.com/mikefarah/yq)
- [cookcli](https://github.com/cooklang/cookcli)
- [imagemagick](https://imagemagick.org)
- [pandoc](https://pandoc.org)

## build

```bash
$ make
```

## update 3rd party data

### letterboxd

```bash
$ uv run ./scripts/update/letterboxd.py
```

### discogs

```bash
$ uv run ./scripts/update/discogs.py --token <personal access token>
```

### ledger

```bash
$ uv run ./scripts/update/ledger.py [--file <main ledger file>]
```

## run

```bash
$ make serve
```

## deploy

Spindle updates the data at 00:00 UTC, signing changes as robot.galaiko.rocks.
It deploys master on push and at 01:00 UTC. Both jobs also run manually.
The repository secrets are `SITE_WRITER_KEY_B64`, `GITHUB_MIRROR_KEY_B64`,
`FINANCE_REPO_DID`, `LFS_PASSWORD`, `DISCOGS_API_KEY` and the app-scoped `FLY_API_TOKEN`.

To deploy manually with a [fly.io][] account:

```
$ fly deploy
```

[fly.io]: https://fly.io
