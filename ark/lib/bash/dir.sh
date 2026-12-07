# These should all be shell functions.
builtin unalias cwf up dn 2>/dev/null || :

# This file works whether it's being executed OR sourced.
cwf() {
    printf '%s\n' "${BASH_SOURCE[1]:-/dev/stdin}"
}

# All the parent dirs that contain a bin lib and etc in them, linearly ordered.
up() { _dirs up "$@"; }

# All the child dirs that contain a bin in them.
dn() { _dirs dn "$@"; }

# up bin lib etc --from "$path"
_dirs() {
    local direction=$1 start=$PWD directory from_file=
    local -a names=()
    shift
    while (( $# )); do
        case $1 in
            --from)
                (( $# >= 2 )) || return 2
                start=$2
                shift ;;
            *) names+=("$1") ;;
        esac
        shift
    done
    if [[ -f $start ]]; then
        start=$(dirname -- "$start") || return
        from_file=1
    fi
    start=$(CDPATH= builtin cd -P -- "$start" && pwd -P) || return
    if [[ $direction == up ]]; then
        [[ $from_file ]] && _dir_match "$start" "${names[@]}" || :
        while [[ $start != / ]]; do
            start=${start%/*}
            start=${start:-/}
            _dir_match "$start" "${names[@]}" || :
        done
    else
        (
            set -o pipefail
            find "$start" -mindepth 1 -type d -print0 |
                while IFS= read -r -d '' directory; do
                    _dir_match "$directory" "${names[@]}" || :
                done
        )
    fi
}

# A place has all the things named in the search.
_dir_match() {
    local directory=$1 name
    shift
    for name; do
        [[ -e ${directory%/}/$name || -L ${directory%/}/$name ]] || return 1
    done
    printf '%s\n' "$directory"
}
