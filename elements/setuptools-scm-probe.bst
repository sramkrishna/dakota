kind: manual

# Diagnostic probe: fetch the SAME setuptools_scm source git_repo uses
# for freedesktop-sdk.bst:components/python3-setuptools-scm.bst and
# inspect what ends up in the worker's sandbox when the action runs
# via REAPI.
#
# Reproduces the exact git describe call that was timing out at 40s:
#   git --git-dir /buildstream-build/.git describe
#     --dirty --tags --long --abbrev=40 --match 'setuptools-scm-*'
#
# Expected outputs (if healthy sandbox): tag present under refs/tags,
# describe returns in milliseconds.
# Expected outputs (pathology): no matching tag ref, describe walks
# ancestry forever, hits 60s timeout.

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
  - 'echo "=== cwd ==="; pwd'
  - 'echo "=== top of tree ==="; ls -la | head -30'
  - 'echo "=== .git listing ==="; ls -la .git 2>&1 || echo "(no .git dir)"'
  - 'echo "=== .git/refs/tags ==="; ls -la .git/refs/tags/ 2>&1 || echo "(no refs/tags)"'
  - 'echo "=== .git/packed-refs ==="; (cat .git/packed-refs 2>&1 | head -40) || echo "(no packed-refs)"'
  - 'echo "=== .git/HEAD ==="; cat .git/HEAD 2>&1'
  - 'echo "=== git rev-parse HEAD ==="; git rev-parse HEAD'
  - 'echo "=== git for-each-ref (first 40) ==="; git for-each-ref --format=''%(refname) %(objecttype) %(objectname:short=12) -> %(*objectname:short=12)'' 2>&1 | head -40'
  - 'echo "=== matched setuptools-scm tag inspection ==="; git for-each-ref ''refs/tags/setuptools-scm-*'' --format=''%(refname) type=%(objecttype)'' 2>&1'
  - 'echo "=== TEST: EXACT failing command ==="; time timeout 60 git --git-dir /buildstream-build/.git describe --dirty --tags --long --abbrev=40 --match ''setuptools-scm-*'' 2>&1; echo "exit: $?"'
  - 'echo "=== TEST: without --dirty ==="; time timeout 60 git --git-dir /buildstream-build/.git describe --tags --long --abbrev=40 --match ''setuptools-scm-*'' 2>&1; echo "exit: $?"'
  - 'echo "=== TEST: minimal describe --tags ==="; time timeout 60 git describe --tags 2>&1; echo "exit: $?"'
  - 'echo "=== probe complete ==="'
  install-commands:
  - mkdir -p "%{install-root}/usr/share/setuptools-scm-probe"
  strip-commands: []
