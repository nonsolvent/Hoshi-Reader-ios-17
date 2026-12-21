# This branch is for old Xcode

`ios17` is kept for building Hoshi Reader for iOS 17 with **Xcode 26.x**, for example on an Intel Mac, which cannot run Xcode 27.

**The current code is on `main`.** Releases from build 31 on are based on it, and it needs Xcode 27.

What is different here:
- The iOS 17 changes are mixed into upstream's files instead of being kept in `Features/iOS17/`.
- `NO_IOS27_SDK` and related workarounds leave out upstream's iOS 27 code.
- It does not include the Reduce Motion shadow fix for the Books ⋯ menu.
- Changes made on `main` do not reach this branch by themselves.

A push to this branch builds and publishes a pre-release, unless the commit message contains `[skip ci]`.
