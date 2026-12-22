<p align="center"><img src="./AppIcon.png" width="108" alt="DockDividerPlus"></p>
<h1 align="center">DockDividerPlus</h1>
<p align="center">Group apps in your Mac Dock with draggable vertical lines.</p>
<p align="center"><strong>English</strong> · <a href="./README.zh-CN.md">简体中文</a></p>
<p align="center"><a href="https://github.com/bilical/DockDividerPlus/releases/latest/download/DockDividerPlus.dmg"><strong>Download DMG</strong></a> · <a href="https://github.com/bilical/DockDividerPlus/releases/latest/download/DockDividerPlus.zip">ZIP</a> · <a href="https://github.com/bilical/DockDividerPlus/releases/latest">Release notes &amp; SHA-256</a></p>

**macOS 13+ · Apple Silicon and Intel · MIT**

Put a line between your browser and your work apps, or keep chat apps together at the end of the Dock. The lines move, magnify and hide with the Dock. Quit the utility when you’re done. No background service, network access or Accessibility permission is required.

## Get started

1. Open the DMG, drag **DockDividerPlus** into **Applications**, then eject the disk image.
2. Launch the app and click **Add divider**. The Dock briefly restarts. A line appears after your last pinned app.
3. Drag the line between two apps. Repeat to add more groups, then click **Done**.
4. To remove a line, drag it away from the Dock until **Remove** appears, then release.

The interface follows your preferred language, with Chinese and English available. The release is ad hoc signed and has no Apple notarization. If macOS blocks the download, you can inspect the code and build it locally.

## How it works

Each line is the icon of a tiny app that exits immediately when clicked. It occupies **one full icon slot**. The design works best with the Dock at the bottom of the screen. A side Dock still shows a vertical line.

DockDividerPlus generates these apps in `~/Library/Application Support/DockDividers.noindex/`, appends an entry to the current user’s Dock preferences and restarts the Dock. It asks Launch Services to unregister each new placeholder to reduce search clutter. Spotlight can still show cached entries. The Dock preference format and this registration behavior are undocumented and may change with macOS.

**Uninstall** by dragging all lines off the Dock first. Then remove DockDividerPlus and the folder above. Removing the folder first may leave question marks in the Dock.

## Build and verify

On a Mac with Xcode Command Line Tools and Ruby, run from the repository root:

```sh
bash build.sh
(cd dist && shasum -a 256 -c SHA256SUMS)
```

The script builds universal binaries and tests placeholder creation, signing, reuse and number selection in a temporary directory without changing your Dock. It writes the DMG, ZIP and checksums to `dist/`. To verify a download, place the release’s SHA256SUMS beside the DMG and run `grep 'DockDividerPlus.dmg$' SHA256SUMS | shasum -a 256 -c -`.

## Contributing

Please include your macOS version, chip and Dock position in [bug reports](https://github.com/bilical/DockDividerPlus/issues). Pull requests run the build and tests. To release, update VERSION and RELEASE.md together on main. Existing releases are skipped.

Inspired by the divider-icon approach in [DockSeparator](https://github.com/DeromirNeves/DockSeparator). Independently implemented in Swift and C. [MIT license](LICENSE).
