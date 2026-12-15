# loong64 / Deepin 25 packaging recipe

`build-deb.sh` is the reproducible recipe used to produce the community
`dms 2.2~beta+loong64.4` deb published as GitHub Release
`loong64-deepin-v2.2-beta.4`.

Source: `port/loong64-deepin` @ `1c06a7f8` (upstream `master` @ `ee50dfb` merged).

Prerequisites (paths in the script are pinned to this build host):

- Go `1.27.3 linux/loong64` at `/tmp/go-toolchain/go`
- source checkout at `/tmp/dux-port` (with `dux-qml-common` submodule populated)
- previous `loong64.3` deb at `/tmp/dux-deb-template/` as the package skeleton

Output: `dms_2.2-beta+loong64.4_loong64.deb` + `SHA256SUMS`.

`RELEASE-NOTES-loong64.4.md` is the release body used for the tag.
This is a community port, not an official `duxlabs-dev/dux-shell` release.
