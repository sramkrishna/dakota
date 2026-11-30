kind: manual

# Minimal probe element to measure per-action REAPI overhead.
# Build commands do almost nothing; total wall time reveals the floor
# cost of dispatching + sandboxing + outputting a cluster action.

build-depends:
# runtime-minimal has no shell; need runtime-gnu for bash + coreutils
# (bst runs each build command through /bin/sh).
- freedesktop-sdk.bst:public-stacks/runtime-gnu.bst

config:
  configure-commands: []
  build-commands:
  - echo "zero.bst build commands start at $(date -u +%s.%N)"
  - echo "hello world"
  - echo "zero.bst build commands end   at $(date -u +%s.%N)"
  install-commands:
  - mkdir -p "%{install-root}/usr/share/zero"
  - 'date -u +%s.%N > "%{install-root}/usr/share/zero/built-at"'
  strip-commands: []
