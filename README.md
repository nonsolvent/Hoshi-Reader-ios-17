# Hoshi Reader for iOS 17

A fork of [Hoshi Reader](https://github.com/Manhhao/Hoshi-Reader), the Japanese EPUB reader with Yomitan dictionary support, that runs on **iOS 17**. For features and usage, see the [upstream README](https://github.com/Manhhao/Hoshi-Reader#readme).

On iOS 18 or later, use the official app from the [App Store](https://apps.apple.com/app/hoshi-reader/id6758244332) instead.

## Requirements

The builds are fakesigned, not signed by Apple, so a stock device will refuse to install them. You need:
- iOS 17
- a jailbreak, such as palera1n
- [AppSync Unified](https://github.com/akemin-dayo/AppSync)

## Install

Download the `.ipa` from [Releases](../../releases) and install it from a computer:

    ideviceinstaller install HoshiReader-ios17.ipa

## Version

Based on Hoshi Reader **1.5.0**, upstream `main` at [`0bbdfc2`](https://github.com/Manhhao/Hoshi-Reader/commit/0bbdfc24224dcc584bedbf71b8e8302d38069d40) (2026-11-13).

## Changes from upstream

- Deployment target lowered to iOS 17.0.
- iOS 18-only features fall back to iOS 17 equivalents:

| Feature | iOS 18+ | iOS 17 |
|---|---|---|
| Reader sheets (appearance, contents, read-along) | Custom sheet size | Standard sheet sizes |
| Opening a gallery image | Zoom transition | Standard full-screen transition |
| Opening a bookshelf | Zoom transition | Standard push transition |
| Reading-time chart paging | Scroll phase tracking | Scroll-position binding |

## License

GNU GPL v3.0.
