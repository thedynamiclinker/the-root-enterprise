# We need to define an abbreviation.
builtin unalias add del 2>/dev/null || :

# A destination's bin goes in $PATH.
add_bin() { _prefix_path add bin "$@"; }
del_bin() { _prefix_path del bin "$@"; }

# Its lib goes in $LD_LIBRARY_PATH, and its lib/python*/ goes in $PYTHONPATH.
add_lib() { _prefix_path add lib "$@"; }
del_lib() { _prefix_path del lib "$@"; }

# Its etc/man goes in $MANPATH.
add_etc() { _prefix_path add etc "$@"; }
del_etc() { _prefix_path del etc "$@"; }

# We use the prefixes system to manage the older system of disconnected paths.
_prefix_path() {
    (( $# >= 3 )) || return 2
    local operation=$1 kind=$2 dir child
    local -a children
    shift 2
    for dir; do
        dir=$(_path_absolute "$dir") || return
        case $kind in
            bin)
                "_path_$operation" BINPATH "$dir"
                _path_project "$operation" PATH "$dir"
                ;;
            lib)
                "_path_$operation" LIBPATH "$dir"
                _path_project "$operation" LD_LIBRARY_PATH "$dir"
                if [[ $operation == add ]]; then
                    while IFS= read -r -d '' child; do
                        _path_project add PYTHONPATH "$child"
                    done < <(_prefix_python "$dir")
                else
                    IFS=: read -r -a children <<< "${_ROOT_ADDED_PYTHONPATH-}"
                    for child in "${children[@]}"; do
                        [[ ${child%/*} == "${dir%/}" ]] && _path_project del PYTHONPATH "$child"
                    done
                fi
                ;;
            etc)
                "_path_$operation" ETCPATH "$dir"
                _path_project "$operation" MANPATH "${dir%/}/man"
                ;;
        esac
    done
    return 0
}

# Its lib/python*/ goes in $PYTHONPATH.
_prefix_python() (
    local child
    unset GLOBIGNORE
    set +f
    shopt -s nullglob
    shopt -u failglob
    for child in "${1%/}"/python*; do
        [[ -d $child && $child != *:* && $child != *$'\n'* ]] && printf '%s\0' "$child"
    done
)

# A place with the 'civ' arch has a bin lib etc, and that's the only requirement.
add_prefix() { _prefix_change add "$@"; }
del_prefix() { _prefix_change del "$@"; }
add() { add_prefix "$@"; }
del() { del_prefix "$@"; }

# Adding a prefix automatically adds dirs in that prefix to paths in the shell.
_prefix_change() {
    (( $# >= 2 )) || return 2
    local operation=$1 prefix kind kinds=${PREFIX_PATHS-bin:lib:etc}
    shift
    for prefix; do
        prefix=$(_path_absolute "$prefix") || return
        "_path_$operation" PREFIXES "$prefix"
        for kind in bin lib etc; do
            if [[ $operation == del || :$kinds: == *:"$kind":* ]]; then
                "${operation}_$kind" "${prefix%/}/$kind"
            fi
        done
        _path_project "$operation" PATH "${prefix%/}/lib/bash"
    done
    export PREFIXES="${PREFIXES-}"
}

# A world is a bunch of places and things.
load_prefixes() {
    _load_prefixes
}

# You can find things in a dst.
refresh_prefixes() {
    _load_prefixes changed
}

# A simple set of shell environment variables stores the information.
_load_prefixes() {
    local prefix file=${PREFIX_FILE:-$HOME/.config/root/prefixes} contents snapshot
    local -a old desired=()
    if [[ -e $file ]]; then
        contents=$(<"$file") || return
        snapshot=$file:$contents
    else
        contents=$ROOT$'\n'$PREFIX
        snapshot=$contents
    fi
    if [[ ${1-} == remember ]]; then
        _root_prefix_snapshot=$snapshot
        return 0
    fi
    [[ ${1-} == changed && ${_root_prefix_snapshot-} == "$snapshot" ]] && return 0
    while IFS= read -r prefix; do
        [[ -n $prefix && $prefix != '#'* ]] || continue
        [[ $prefix == /* ]] || return 2
        prefix=$(_path_absolute "$prefix") || return
        desired+=("$prefix")
    done <<< "$contents"
    IFS=: read -r -a old <<< "${PREFIXES-}"
    for prefix in "${old[@]}"; do
        [[ -n $prefix ]] && del_prefix "$prefix"
    done
    export PREFIXES=
    for prefix in "${desired[@]}"; do
        add_prefix "$prefix" || return
    done
    _root_prefix_snapshot=$snapshot
}
