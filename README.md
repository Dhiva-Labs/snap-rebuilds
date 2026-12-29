# snap-rebuilds

Keeps the released Dhiva Labs snaps patched against Ubuntu security updates.

The Snap Store emails "built with packages from the Ubuntu archive that have
since received security updates" when a snap's staged packages are outdated.
The fix is a rebuild of the same source. This repo does that for every snap
in [`snaps.json`](snaps.json), on GitHub's amd64 and arm64 runners. It's free,
because the repos are public.

## What runs

[`.github/workflows/rebuild.yml`](.github/workflows/rebuild.yml):

- **Every Monday** it builds each snap from the commit in `snaps.json`. It
  compares the staged packages with the live revision's build manifest and
  uploads to the listed channels only when they changed.
- **By hand** (Actions → Rebuild snaps → Run workflow) you can pick snaps by
  name, and choose `force` (always upload) or `no` (build only).

Uploading needs the `SNAPCRAFT_STORE_CREDENTIALS` secret. Without it, the
snaps are kept as workflow artifacts for 30 days.

## When you release a new version of a snap

Update its entry in `snaps.json` in the same change:

- `ref`: the full commit the released snap was built from.
- `version`: the version in its snapcraft.yaml. The build fails if they
  disagree, which catches a wrong `ref`.

CloudDrop is not in the list: its snap needs a build file that this workflow does
not have, so it is built and released by hand.

For a new snap, add an entry with these fields:

- `path`: the folder that holds `snap/snapcraft.yaml`.
- `arches`: the architectures it is released for.
- `channels`: comma separated.
- `prebuild`: optional, a script in [`prebuild/`](prebuild).

Otherwise the weekly job keeps rebuilding the old version. It doesn't
upgrade users, but the new version won't get security rebuilds.

## Store token

The token can upload and release these snaps only, and expires after a
year. Create it and pipe it straight into the secret, so it never lands on
disk:

```bash
snapcraft export-login --snaps=adb-deck,apiworkbench,branchpilot,clouddrop,delta-view,dosedrop,flint-browser,hopwyn,luna-media-player,mockstudio,nearshare,rover-explorer,secureshellgo --acls=package_access,package_push,package_update,package_release --expires="$(date -d '+1 year' +%Y-%m-%d)" - | gh secret set SNAPCRAFT_STORE_CREDENTIALS -R Dhiva-Labs/snap-rebuilds
```

Add a new snap's name to `--snaps` when you add it to `snaps.json`, and run
the command again before the token expires.
