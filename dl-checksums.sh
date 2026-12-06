#!/usr/bin/env sh
set -e
readonly MIRROR=https://github.com/kubernetes-sigs/krew/releases/download

TMPDIR_DL=$(mktemp -d)
trap 'rm -rf "$TMPDIR_DL"' EXIT

dlver() {
    ver=$1
    os=$2
    arch=$3
    archive_type=${4:-tar.gz}
    platform="${os}_${arch}"
    # https://github.com/kubernetes-sigs/krew/releases/download/v0.4.2/krew-linux_amd64.tar.gz.sha256
    url="${MIRROR}/v${ver}/krew-${platform}.${archive_type}.sha256"
    sumfile="${TMPDIR_DL}/krew-${ver}-${platform}.sha256"
    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$sumfile" "$url"; then
        echo "ERROR: failed to download $url" >&2
        exit 1
    fi
    sum=$(awk 'NR==1 {print $1}' "$sumfile")
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "ERROR: invalid sha256 from $url" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl() {
    ver=$1
    printf "  '%s':\n" "$ver"
    dlver "$ver" darwin amd64
    dlver "$ver" darwin arm64
    dlver "$ver" linux amd64
    dlver "$ver" linux arm
    dlver "$ver" linux arm64
    dlver "$ver" windows amd64
}

for v in "${@:-0.5.0}"; do
    dl "$v"
done
