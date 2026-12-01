#!/usr/bin/env bash
# Dependency policy (3.3.2, roadmap #20). The Rust crate's deny.toml allowed four licences and
# refused unknown sources; this keeps the same line for the Cyrius build:
#   1. includes: no absolute or `..` path (cyrius deny), none untrusted or missing (cyrius vet),
#      and no include line in any src/*.cyr but src/lib.cyr (the distlib bundler's rule);
#   2. sources: every [deps.*] in cyrius.cyml is a first-party git repository pinned to a
#      release tag, with no `path` or `branch`;
#   3. lock: cyrius.lock commit-pins each of them at that tag, and every commit row in it is
#      first-party;
#   4. licences: each dep's own cyrius.cyml, at the pinned tag in the cyrius dep cache, names a
#      licence on the allow-list. Run `cyrius deps` first so the cache holds those tags.
# Exits 1 on any violation, listing each one.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

FIRST_PARTY="https://github.com/MacCracken/"
ALLOWED_LICENSES="GPL-3.0-only GPL-3.0-or-later LGPL-3.0-only MIT Apache-2.0 BSD-2-Clause BSD-3-Clause Unicode-3.0"
DEP_CACHE="${CYRIUS_HOME:-$HOME/.cyrius}/deps"
fail=0
nbad=0
bad() { echo "dep-policy: FAIL: $*"; fail=1; nbad=$((nbad + 1)); }

# 1. Includes.
for f in src/lib.cyr tests/tcyr/*.tcyr tests/*.tcyr tests/*.bcyr tests/*.fcyr; do
    cyrius deny "$f" >/dev/null 2>&1 || bad "$f: an absolute or '..' include (cyrius deny $f)"
    cyrius vet "$f" >/dev/null 2>&1 || bad "$f: an untrusted or missing include (cyrius vet $f)"
done
for f in src/*.cyr; do
    [ "$f" = "src/lib.cyr" ] && continue
    if grep -qE '^[[:space:]]*include[[:space:]]+"' "$f"; then
        bad "$f has an include line; only src/lib.cyr may"
    fi
done

# 2. Sources, from cyrius.cyml: name<TAB>git<TAB>tag<TAB>path<TAB>branch per [deps.NAME].
deps=$(awk '
    /^\[/ {
        name = ""
        if ($0 ~ /^\[deps\.[A-Za-z0-9_-]+\]/) {
            name = $0; sub(/^\[deps\./, "", name); sub(/\].*$/, "", name); order[++n] = name
        }
        next
    }
    name != "" && /^[A-Za-z_]+[[:space:]]*=/ {
        key = $1; val = $0
        sub(/^[^=]*=[[:space:]]*/, "", val); sub(/[[:space:]]+#.*$/, "", val); gsub(/"/, "", val)
        kv[name, key] = val
    }
    END {
        for (i = 1; i <= n; i++) {
            d = order[i]
            printf "%s\t%s\t%s\t%s\t%s\n", d, kv[d, "git"], kv[d, "tag"], kv[d, "path"], kv[d, "branch"]
        }
    }' cyrius.cyml)

if [ -z "$deps" ]; then echo "dep-policy: no [deps.*] sections"; fi
while IFS=$'\t' read -r name git tag path branch; do
    [ -z "$name" ] && continue
    before=$nbad
    case "$git" in
        "$FIRST_PARTY"*) ;;
        *) bad "[deps.$name] git '$git' is not first-party ($FIRST_PARTY)";;
    esac
    [[ "$tag" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || bad "[deps.$name] tag '$tag' is not a release tag X.Y.Z"
    [ -z "$path" ] || bad "[deps.$name] has a path override ('$path'); it must resolve from git"
    [ -z "$branch" ] || bad "[deps.$name] follows a branch ('$branch'); pin a tag"

    # 3. Lock: a commit row for this dep at this tag.
    if ! awk -F'\t' -v n="$name" -v g="$git" -v t="$tag" '
        $1 == "commit" && $3 == n && $4 == g && $5 == t && length($2) == 40 && $2 ~ /^[0-9a-f]+$/ { found = 1 }
        END { exit found ? 0 : 1 }' cyrius.lock; then
        bad "cyrius.lock has no commit pin for $name $tag ($git); run 'cyrius deps'"
    fi

    # 4. Licence of the pinned tag.
    manifest="$DEP_CACHE/$name/$tag/cyrius.cyml"
    if [ ! -f "$manifest" ]; then
        bad "$name $tag is not in the dep cache ($manifest); run 'cyrius deps' first"
        continue
    fi
    lic=$(awk -F'"' '/^license[[:space:]]*=/ { print $2; exit }' "$manifest")
    allowed=0
    for a in $ALLOWED_LICENSES; do [ "$lic" = "$a" ] && allowed=1; done
    [ "$allowed" = 1 ] || bad "$name $tag licence '${lic:-none}' is not on the allow-list ($ALLOWED_LICENSES)"
    [ "$nbad" -eq "$before" ] && echo "dep-policy: ok  $name $tag  ${lic}  $git"
done <<< "$deps"

# Every commit row in the lock, including any transitive dep, must be first-party.
while IFS=$'\t' read -r kind _sha name url _tag; do
    [ "$kind" = "commit" ] || continue
    case "$url" in
        "$FIRST_PARTY"*) ;;
        *) bad "cyrius.lock pins $name from '$url', which is not first-party";;
    esac
done < cyrius.lock

if [ "$fail" -ne 0 ]; then
    echo "dep-policy: violations found"
    exit 1
fi
echo "dep-policy: clean"
