# Hoshi Reader for iOS 17

A fork of [Hoshi Reader](https://github.com/Manhhao/Hoshi-Reader), the Japanese EPUB reader with Yomitan dictionary support by [Manhhao](https://github.com/Manhhao), that runs on **iOS 17**. It is maintained independently and is not affiliated with or endorsed by the original author.

It is the same app: no features were added or removed. The only changes are the ones needed for iOS 17 to install and run it. For the app itself (features, screenshots, help), see the [upstream README](https://github.com/Manhhao/Hoshi-Reader#readme).

**If your device runs iOS 18 or later, use the official app** from the [App Store](https://apps.apple.com/app/hoshi-reader/id6758244332) or its TestFlight instead.

## For jailbroken (rooted) devices only

The builds are **fakesigned, not signed by Apple**. A stock iPhone or iPad will refuse to install them.

You need:
- iOS 17 (developed on an iPad 6 with iOS 17.7.10)
- a jailbreak, such as palera1n
- [AppSync Unified](https://github.com/akemin-dayo/AppSync), which lets iOS accept fakesigned apps

Install the `.ipa` from the [Releases](../../releases) page by opening it in Filza on the device, or from a computer:

```
ideviceinstaller install HoshiReader-ios17.ipa
```

On a semi-tethered jailbreak, apps installed this way won't open after a full reboot until you re-jailbreak.

## Version

| | |
|---|---|
| Based on | Hoshi Reader **1.5.0**, upstream `main` at [`0bbdfc2`](https://github.com/Manhhao/Hoshi-Reader/commit/0bbdfc24224dcc584bedbf71b8e8302d38069d40) (2026-11-13) |
| Branch | `ios17` |
| hoshidicts | [`34074bd`](https://github.com/Manhhao/hoshidicts/commit/34074bdfabd46f18195fc085cd56659871a12cd9), with its platform minimum lowered to iOS 17 at build time |

## Changes from upstream

- Deployment target lowered from iOS 18.0 / 18.6 to **17.0** (app and Share Extension).
- The tab bar uses the iOS 17 `.tabItem` form instead of the iOS 18 `Tab` syntax. It looks the same.
- iOS 18-only APIs are gated behind availability checks, with iOS 17 fallbacks:

| Feature | iOS 18+ | iOS 17 |
|---|---|---|
| Reader sheets (appearance, contents, read-along) | Custom sheet size | Standard sheet sizes |
| Opening a gallery image | Zoom transition | Standard full-screen transition |
| Opening a bookshelf | Zoom transition | Standard push transition |
| Reading-time chart paging | Scroll phase and geometry tracking | Scroll-position binding |

iOS 26 features, such as Liquid Glass, were already behind availability checks upstream and are unchanged.

GitHub's Macs only have Xcode 26, so the release builds set `NO_IOS27_SDK`, which skips the code that needs the iOS 27 SDK (foldable and split-screen layout in the reader, bookshelf and statistics). The code is still there: building with Xcode 27 and without the flag includes it as upstream does. On iOS 18 to 26 the release builds behave like upstream.

## Building

[`.github/workflows/build-ios17.yml`](.github/workflows/build-ios17.yml) builds it on a GitHub-hosted Mac with no Apple account:

1. Resolves the Swift packages and lowers hoshidicts' platform minimum to iOS 17.
2. Builds a Release build with code signing disabled.
3. Fakesigns it with `ldid`, keeping the app's memory entitlements.
4. Publishes the `.ipa` as a pre-release.

It runs on every push to `ios17`, or by hand from the Actions tab.

## Credits and license

Hoshi Reader is made by [Manhhao](https://github.com/Manhhao). Please support the original project ([Ko-fi](https://ko-fi.com/manhhao), [GitHub Sponsors](https://github.com/sponsors/Manhhao)). Report problems that also happen in the official app [upstream](https://github.com/Manhhao/Hoshi-Reader/issues). Problems specific to iOS 17 belong here, not upstream.

Licensed under the [GNU GPL v3.0](LICENSE), like upstream. Library licenses are listed in the [upstream README](https://github.com/Manhhao/Hoshi-Reader#libraries).
