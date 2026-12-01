kind: manual

# Diagnostic probe for worker-sandbox git describe. Fixes to v2:
# - look at /buildstream-build/.git (where git_repo stages), not cwd/.git
#   (cwd = /buildstream-build/setuptools-scm because of command-subdir)
# - each command guarded with `|| true` so shell -e doesn't bail early
# - minimal shell: single line with semicolons so all probes run

build-depends:
- freedesktop-sdk.bst:public-stacks/runtime-gnu.bst
- freedesktop-sdk.bst:components/git.bst

sources:
- kind: git_repo
  url: github:pypa/setuptools_scm.git
  track: setuptools-scm-v*
  exclude:
  - "*dev*"
  - "*vcs-*"
  ref: setuptools-scm-v10.3.4-0-gb27f5973c4e24cdbca08f8c003e431e220f52a40

variables:
  command-subdir: setuptools-scm

config:
  configure-commands: []
  build-commands:
  - |
    set +e
    GITDIR=/buildstream-build/.git
    PARENT=/buildstream-build
    echo "=== cwd ==="; pwd
    echo "=== ls /buildstream-build (parent) ==="; ls -la "$PARENT" 2>&1 | head -40
    echo "=== /buildstream-build/.git existence check ==="; ls -la "$GITDIR" 2>&1 | head -40
    echo "=== /buildstream-build/.git/refs/tags ==="; ls -la "$GITDIR/refs/tags/" 2>&1
    echo "=== /buildstream-build/.git/packed-refs ==="; (cat "$GITDIR/packed-refs" 2>&1 | head -40); echo "---"
    echo "=== /buildstream-build/.git/HEAD ==="; cat "$GITDIR/HEAD" 2>&1; echo "---"
    echo "=== git for-each-ref via --git-dir ==="; git --git-dir "$GITDIR" for-each-ref --format='%(refname) %(objecttype) %(objectname:short=12)' 2>&1 | head -40
    echo "=== matched tag inspection ==="; git --git-dir "$GITDIR" for-each-ref 'refs/tags/setuptools-scm-*' --format='%(refname) type=%(objecttype)' 2>&1
    echo "=== TEST A: EXACT failing command ==="; time timeout 60 git --git-dir "$GITDIR" describe --dirty --tags --long --abbrev=40 --match 'setuptools-scm-*' 2>&1; echo "A exit: $?"
    echo "=== TEST B: without --dirty ==="; time timeout 60 git --git-dir "$GITDIR" describe --tags --long --abbrev=40 --match 'setuptools-scm-*' 2>&1; echo "B exit: $?"
    echo "=== TEST C: without --match ==="; time timeout 60 git --git-dir "$GITDIR" describe --dirty --tags --long --abbrev=40 2>&1; echo "C exit: $?"
    echo "=== TEST D: minimal ==="; time timeout 60 git --git-dir "$GITDIR" describe --tags 2>&1; echo "D exit: $?"
    echo "=== TEST E: diff-index (the slow part of --dirty) ==="; time timeout 30 git --git-dir "$GITDIR" diff-index --quiet HEAD 2>&1; echo "E exit: $?"
    echo "=== probe complete ==="
    exit 0
  install-commands:
  - mkdir -p "%{install-root}/usr/share/setuptools-scm-probe"
  strip-commands: []
