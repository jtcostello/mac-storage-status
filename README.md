# Storage Status

A tiny macOS menu bar app that shows calm storage details only when you click its icon.

<img src="docs/storage-status-menu.png" alt="Storage Status menu" width="192">

## Behavior

- No Dock icon or main window.
- Storage details only appear after clicking the menu bar icon.
- The available-space number turns dark orange below 20 GB and dark red below 10 GB.
- The session line says how much storage was used or freed since the app opened.
- Small session changes within 500 MB stay gray.
- Overall storage refreshes when the menu opens and every 2 seconds while it is open.
- Folder sizes refresh when the menu opens and every 6 seconds while it is open.
- Refresh timers stop when the menu closes.

## Build

```sh
swift test
./scripts/build-app.sh
```

The app bundle is created at `.build/release/Storage Status.app`.

## Run

Open `.build/release/Storage Status.app`. The app has no Dock icon. Click the menu bar drive icon to show available and total storage, a small session-used/freed line, and folder usage for Documents and Desktop.

Use the Quit item at the bottom of the menu to close the app.

## Install

For normal use, copy the built app into `/Applications`:

```sh
cp -R ".build/release/Storage Status.app" /Applications/
```

If a previous copy is running, quit it from the menu bar first.

## Start At Login

1. Open System Settings.
2. Go to General -> Login Items & Extensions.
3. Add `/Applications/Storage Status.app` under Open at Login.

The app is manual-launch only by design. macOS handles launching it at login after you add it there.

## Updating The App

Rebuild and replace the copy in `/Applications`:

```sh
./scripts/build-app.sh
cp -R ".build/release/Storage Status.app" /Applications/
```

As long as the app stays named `Storage Status.app` and remains in `/Applications`, the login item should continue pointing to it after replacement. If macOS ever stops opening it at login, remove and re-add it in Login Items.

## Test Storage Changes

Create a temporary 500 MB file on the Desktop:

```sh
mkfile 500m ~/Desktop/storage-test-500mb.bin
```

Remove it after testing:

```sh
rm ~/Desktop/storage-test-500mb.bin
```
