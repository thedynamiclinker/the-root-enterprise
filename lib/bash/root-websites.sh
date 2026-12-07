# Website publishing functions for get-root.

build_site() (
    local slug=$1 repo=$src/$1 branch prompt home
    if ! is_checkout "$repo"; then
        error "missing website checkout $repo; run make get-root"
        return 1
    fi
    branch=$(git -C "$repo" symbolic-ref --quiet --short HEAD) || return
    if [[ $branch != master ]]; then
        error "the production website $slug is published from master; found $branch"
        return 1
    fi
    cd -- "$repo" || return
    printf 'Building and publishing %s\n' "$slug"
    prompt="Build and verify the website in this Git checkout ($slug) using its existing project conventions. For a static site without a build step, verify that its tracked pages and assets can be served as they are. Use existing updates and keep the site's purpose and design intact. Do not edit other repositories, make commits, push, or deploy. Exit successfully with a short description of the build or verification."
    if [[ $slug == thedynamiclinker/thedynamiclinker.com ]]; then
        prompt+=" This checkout's editor uses the shared Root Enterprise GitHub Pages checkout as its documented HTML fallback. If there is no local static site build, verify this checkout's source and editor without duplicating the shared site."
    fi
    run "${ROOT_LORD:-lord}" -f --permission write -- "$prompt" || return
    case $slug in
        thedynamiclinker/wethenameless.com) home=$repo/site/index.html ;;
        thedynamiclinker/thedynamiclinker.com)
            home=$repo/site/index.html
            if [[ ! -e $home ]]; then home=$src/the-root-enterprise/the-root-enterprise.github.io/index.html; fi ;;
        *) home=$repo/index.html ;;
    esac
    if ! $dry_run && [[ ! -s $home ]]; then
        error "the website build did not produce $home"
        return 1
    fi
    commit_one "$repo" || return
    push_one "$repo"
)

wrangler_command() {
    if [[ -n ${ROOT_WRANGLER:-} ]]; then
        wrangler=("$ROOT_WRANGLER")
    elif command -v wrangler >/dev/null; then
        wrangler=(wrangler)
    else
        wrangler=(npx --yes wrangler@4)
    fi
}

export_site() {
    local repo=$1 tree=$2 out=$3
    mkdir -p -- "$out" || return
    git -C "$repo" archive "$tree" | tar -xf - -C "$out"
}

deploy_ld() (
    local repo=$src/thedynamiclinker/thedynamiclinker.com
    local shared=$src/the-root-enterprise/the-root-enterprise.github.io
    local revision=$1 shared_revision=$2 stage
    if $dry_run; then
        printf 'Deploy %s or %s to Cloudflare Worker the-root-enterprise-site\n' "$repo/site" "$shared"
        return
    fi
    stage=$(mktemp -d) || return
    trap 'rm -rf -- "$stage"' EXIT
    if git -C "$repo" cat-file -e "$revision:site/index.html" 2>/dev/null; then
        export_site "$repo" "$revision:site" "$stage/site" || return
    else
        export_site "$shared" "$shared_revision" "$stage/site" || return
        rm -rf -- "$stage/site/.github"
        rm -f -- "$stage/site/Makefile" "$stage/site/GNUmakefile" "$stage/site/.nojekyll"
    fi
    cp -- "$prefix/lib/cloudflare/thedynamiclinker.jsonc" "$stage/wrangler.jsonc" || return
    cp -- "$prefix/lib/cloudflare/thedynamiclinker.mjs" "$stage/worker.mjs" || return
    wrangler_command
    cd -- "$stage" || return
    "${wrangler[@]}" deploy --config wrangler.jsonc
)

deploy_wtn() (
    local repo=$src/thedynamiclinker/wethenameless.com revision=$1 stage
    if $dry_run; then
        printf 'Deploy %s to Cloudflare Worker wethenameless-site\n' "$repo/site"
        return
    fi
    stage=$(mktemp -d) || return
    trap 'rm -rf -- "$stage"' EXIT
    git -C "$repo" archive "$revision" site worker.mjs wrangler.jsonc | tar -xf - -C "$stage" || return
    wrangler_command
    cd -- "$stage" || return
    "${wrangler[@]}" deploy --config wrangler.jsonc
)

websites() {
    local slug result=0 pages
    local -A published=()
    pages=$(public_catalog | awk '/\.github\.io$/') || return
    for slug in $pages thedynamiclinker/thedynamiclinker.com thedynamiclinker/wethenameless.com; do
        if build_site "$slug"; then
            published[$slug]=$(git -C "$src/$slug" rev-parse HEAD) || return
        else
            result=1
        fi
    done
    if [[ ${published[thedynamiclinker/thedynamiclinker.com]:-} &&
        ${published[the-root-enterprise/the-root-enterprise.github.io]:-} ]]; then
        deploy_ld "${published[thedynamiclinker/thedynamiclinker.com]}" \
            "${published[the-root-enterprise/the-root-enterprise.github.io]}" || result=1
    fi
    if [[ ${published[thedynamiclinker/wethenameless.com]:-} ]]; then
        deploy_wtn "${published[thedynamiclinker/wethenameless.com]}" || result=1
    fi
    return "$result"
}
