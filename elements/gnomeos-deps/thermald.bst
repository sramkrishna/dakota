kind: autotools

sources:
- kind: git_repo
  url: github:intel/thermal_daemon.git
  track: "v*"
  ref: v2.5.10-0-g88369b42ec523787081b9bf8811b364e2a3d5f2d

# When this file lives in dakota but acts as a junction override, bst
# resolves every unqualified reference against dakota's filesystem — so
# both includes and (build-)depends must spell the gbm ones with the
# junction prefix. Only fdsdk refs already have their junction prefix.
build-depends:
- (@): gnome-build-meta.bst:include/gcc-for-recc.yml
- gnome-build-meta.bst:buildsystems/autotools.bst
- gnome-build-meta.bst:sdk/gtk-doc.bst

depends:
- gnome-build-meta.bst:core-deps/upower.bst
- freedesktop-sdk.bst:components/libevdev.bst
- freedesktop-sdk.bst:public-stacks/runtime-minimal.bst
- gnome-build-meta.bst:sdk/glib.bst

variables:
  conf-local: >-
    --with-systemdsystemunitdir=%{indep-libdir}/systemd/system
