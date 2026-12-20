# AyuGram Desktop 7.2.9 for Windows x64

Unofficial Windows Release build based on [AyuGram v7.2.9](https://github.com/AyuGram/AyuGramDesktop/tree/v7.2.9). See the [upstream license](https://github.com/AyuGram/AyuGramDesktop/blob/v7.2.9/LICENSE) and [build instructions](https://github.com/AyuGram/AyuGramDesktop/blob/v7.2.9/docs/building-win.md).

The patch changes the local account limit to 300, adds F6 for the next signed-in account and F7 to add an account, displays the account position, remembers the last account menu scroll position during the session, and disables automatic updates. Account availability and server limits still apply.

Run build.cmd in a clean Windows x64 build environment with Visual Studio 2026, MSVC 14.44 with ATL and MFC, SDK 10.0.26100.0, Python 3, Git, CMake and Ninja. Use a fresh temporary directory for each build. The script downloads the tagged source and its submodules, applies the patch, builds the dependencies and creates AyuGram-x64.zip.

This Release build caches account positions until the list or order changes. An optional empty file named `ayu-light-mode.flag` beside the executable enables the built-in power-saving mode on startup. Remove that flag and restart to restore normal power-saving behavior.

This Windows build requires the user's own Telegram application credentials locally. It contains no working credentials or fallback test API. Before use, create `ayu-local-api.bin` next to the executable from your own API ID (positive little-endian 32-bit integer) followed by the API hash (32 lowercase ASCII hex bytes), protected with Windows DPAPI for the current user without additional entropy. The client fails closed if this file is missing or invalid. Never upload that file or account data.

On Windows, Mini Apps require WebView2 with the current account's own persistent browser directory. If WebView2 cannot open it, the Mini App cannot use the older shared browser. Existing account directories are preserved. When the primary window changes accounts and the previous session has no other open window, its Mini Apps close. Unsaved form input may be lost. Switching back reuses that account's cookies, cache and site storage. Browser characteristics such as the user agent are unchanged. This change does not clear on-disk data. The build script applies Webview-account-storage.patch to the pinned lib_webview submodule.

The build is unsigned. Keep a local backup before upgrading. No profile data is included in the repository or artifact.
