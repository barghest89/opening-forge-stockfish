#!/usr/bin/env bash
# Run only after reviewing the engine build, source archive and 16 KiB device test.
# Uses an existing authenticated gh CLI session; never accepts credentials as arguments.
set -euo pipefail
set +x
repo=barghest89/opening-forge-stockfish
if [[ $# != 2 ]]; then
  echo "Usage: bash publish-release.sh TAG ASSET_DIRECTORY" >&2
  exit 1
fi
tag="$1"
dir="$2"
[[ "$tag" =~ ^stockfish-[0-9]+-android-arm64-16k(-r[0-9]+)?$ ]] || {
  echo "Unexpected release tag" >&2; exit 1;
}
cd "$dir"
for file in libstockfish.so stockfish-source.tar.gz SHA256SUMS BUILD.md GPLv3.txt; do
  test -s "$file" || { echo "Missing asset: $file" >&2; exit 1; }
done
python3 - <<'PY'
import re
from pathlib import Path
lines = Path("SHA256SUMS").read_text().splitlines()
names = set()
for line in lines:
    match = re.fullmatch(r"[a-f0-9]{64}  (libstockfish\.so|stockfish-source\.tar\.gz|BUILD\.md|GPLv3\.txt)", line)
    if not match or match[1] in names:
        raise SystemExit("Unexpected checksum manifest entry")
    names.add(match[1])
if names != {"libstockfish.so", "stockfish-source.tar.gz", "BUILD.md", "GPLv3.txt"}:
    raise SystemExit("Incomplete checksum manifest")
PY
sha256sum -c SHA256SUMS
test "$(gh repo view "$repo" --json visibility --jq .visibility)" = PUBLIC
if gh release view "$tag" --repo "$repo" >/dev/null 2>&1; then
  echo "Release already exists. Never overwrite published engine assets." >&2
  exit 1
fi
tags=$(gh api --paginate "repos/$repo/tags" --jq '.[].name')
if grep -Fxq "$tag" <<<"$tags"; then
  echo "Tag already exists. Inspect it instead of overwriting." >&2
  exit 1
fi
gh release create "$tag" --repo "$repo" --target main --draft \
  --title "$tag" --notes-file BUILD.md \
  libstockfish.so stockfish-source.tar.gz SHA256SUMS BUILD.md GPLv3.txt
echo "Draft created. Review and publish in GitHub only after device and source verification."
sha256sum libstockfish.so
