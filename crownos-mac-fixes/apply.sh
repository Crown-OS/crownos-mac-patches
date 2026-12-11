#!/bin/sh
# Applies the pending Mac compatibility fixes to a CrownOS workspace checkout.
#
#   crownos-mac-fixes/apply.sh WORKSPACE
#
# WORKSPACE is a clone of Crown-OS/crownos with its submodules (as the
# crownos-mac "CrownOS packages" action makes). Each folder here is named after
# the submodule its patches go into. Only component folders in this directory
# are applied; the unmerged archive lives under the repository's reference/.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
ws=${1:?usage: apply.sh WORKSPACE}

for dir in "$here"/*/; do
    name=$(basename "$dir")
    set -- "$dir"*.patch
    [ -e "$1" ] || continue
    [ -d "$ws/$name" ] || { echo "apply.sh: no component $name in $ws" >&2; exit 1; }
    echo "applying $# patch(es) to $name"
    git -C "$ws/$name" -c user.name="${GIT_COMMITTER_NAME:-crownos-mac}" \
        -c user.email="${GIT_COMMITTER_EMAIL:-crownos-mac@localhost}" am --3way "$@"
done
