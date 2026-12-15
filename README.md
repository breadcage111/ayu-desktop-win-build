# AyuGram Desktop 7.2.9 for Windows x64

Unofficial test build based on [AyuGram v7.2.9](https://github.com/AyuGram/AyuGramDesktop/tree/v7.2.9). See the [upstream license](https://github.com/AyuGram/AyuGramDesktop/blob/v7.2.9/LICENSE) and [build instructions](https://github.com/AyuGram/AyuGramDesktop/blob/v7.2.9/docs/building-win.md).

The patch changes the local account limit to 300, adds F6 for the next signed-in account and F7 to add an account, displays the account position, remembers the last account menu scroll position during the session, and disables automatic updates. Account availability and server limits still apply.

Run build.cmd in a clean Windows x64 build environment with Visual Studio 2026, MSVC 14.44 with ATL and MFC, SDK 10.0.26100.0, Python 3, Git, CMake and Ninja. Use a fresh temporary directory for each build. The script downloads the tagged source and its submodules, applies the patch, builds the dependencies and creates AyuGram-x64.zip. The test build uses TDESKTOP_API_TEST. It is unsigned and intended for development. Do not use a production profile for testing. No personal session data or API keys are needed to compile.
