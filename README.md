# Opening Forge Stockfish builds

Public distribution of the standalone GPL-licensed Stockfish UCI executable used by Opening Forge on Android ARM64. This is not the Opening Forge application source repository.

## Releases

Each engine version/toolchain combination has its own immutable release tag. The initial planned tag is `stockfish-18-android-arm64-16k`. **No engine is available until the verified release assets have been published.**

A complete release contains:

- `libstockfish.so`: standalone UCI executable (named for Android native packaging).
- `stockfish-source.tar.gz`: complete corresponding upstream source, embedded NNUE networks, build scripts and build instructions.
- `SHA256SUMS`: checksums of the four other release assets.
- `BUILD.md`: source archive identity, toolchain, build flags and reproduction instructions.
- `GPLv3.txt`: GNU General Public License, version 3.

Download the **release asset** named stockfish-source.tar.gz rather than GitHub's automatically generated source ZIP. The release asset is the complete corresponding engine source. Old releases should remain available for recipients of previously distributed binaries.

Stockfish is developed by the [Stockfish developers](https://github.com/official-stockfish/Stockfish). Stockfish is licensed under GPL version 3 or later. This project is not affiliated with or endorsed by the Stockfish team.

## Verification

Download all five release assets into one directory and run `sha256sum -c SHA256SUMS`. For application builds, additionally compare the executable SHA-256 against the independently pinned value in the application repository; the release manifest alone is not a trust anchor.

Builds use Android NDK r28c, ARMv8, embedded networks and 16 KiB ELF load alignment. A release must pass ELF and UCI checks and a real 16 KiB Android device check before being distributed. See the release-specific BUILD.md for the exact recipe and validation details.

## Maintainer release upload

After the engine CI job and independent review, upload the five assets via GitHub's New release page, or run `bash publish-release.sh TAG ASSET_DIRECTORY` with an authenticated GitHub CLI. The helper validates the checksum manifest, refuses existing releases/tags, and creates a draft only. Review and publish the draft manually. Never add authentication tokens to this repository.
