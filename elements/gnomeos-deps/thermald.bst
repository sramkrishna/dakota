kind: autotools

sources:
- kind: git_repo
  url: github:intel/thermal_daemon.git
  track: "v*"
  ref: v2.5.10-0-g88369b42ec523787081b9bf8811b364e2a3d5f2d

build-depends:
# This include lives in gbm, not dakota — reach it through the junction
# or bst fails loading with "Could not find file at /work/project/include/".
- (@): gnome-build-meta.bst:include/gcc-for-recc.yml
- buildsystems/autotools.bst
- sdk/gtk-doc.bst

depends:
- core-deps/upower.bst
- freedesktop-sdk.bst:components/libevdev.bst
- freedesktop-sdk.bst:public-stacks/runtime-minimal.bst
- sdk/glib.bst

variables:
  conf-local: >-
    --with-systemdsystemunitdir=%{indep-libdir}/systemd/system
