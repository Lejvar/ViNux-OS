# Calamares package

Build the recipe in `packages/calamares/` as a regular user on an Arch-based
host. Install its dependencies and the Arch package-building tools before
running `makepkg`. From the repository root:

```sh
(cd packages/calamares && makepkg)
mkdir -p packages/local
cp packages/calamares/calamares-3.4.2-3-x86_64.pkg.tar.zst packages/local/
repo-add packages/local/vinux.db.tar.gz packages/local/calamares-3.4.2-3-x86_64.pkg.tar.zst
```

The compiled package and repository database stay local. The
[build guide](../scripts/README.md) shows how to configure the Archiso profile
to use this repository.
