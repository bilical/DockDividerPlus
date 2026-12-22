import Cocoa

typealias Tile = [String: Any]
let fm = FileManager.default
let dir = fm.homeDirectoryForCurrentUser.appendingPathComponent(
  "Library/Application Support/DockDividers.noindex")
let dock = "com.apple.dock" as CFString
let key = "persistent-apps" as CFString
func items() -> [Tile] {
  CFPreferencesAppSynchronize(dock)
  return CFPreferencesCopyAppValue(key, dock) as? [Tile] ?? []
}
func alert(_ title: String, _ message: String, _ buttons: [String]) -> Int {
  let a = NSAlert()
  a.messageText = title
  a.informativeText = message
  buttons.forEach { a.addButton(withTitle: $0) }
  NSApp.activate(ignoringOtherApps: true)
  return a.runModal().rawValue - 1000
}
func id(_ t: Tile) -> String { (t["tile-data"] as? Tile)?["bundle-identifier"] as? String ?? "" }
func line(_ i: Int) -> String { "local.bilical.DockDividers.line\(i)" }
func run(_ path: String, _ args: [String]) throws {
  let p = Process()
  p.executableURL = URL(fileURLWithPath: path)
  p.arguments = args
  try p.run()
  p.waitUntilExit()
  guard p.terminationStatus == 0 else { throw CocoaError(.executableRuntimeMismatch) }
}
func prepare(_ i: Int, at folder: URL) throws -> URL {
  let u = folder.appendingPathComponent("Divider \(i).app", isDirectory: true)
  if fm.fileExists(atPath: u.path) {
    guard Bundle(url: u)?.bundleIdentifier == line(i) else {
      throw CocoaError(.fileWriteFileExists)
    }
    return u
  }
  try fm.createDirectory(at: folder, withIntermediateDirectories: true)
  let tmp = folder.appendingPathComponent(UUID().uuidString + ".app")
  let c = tmp.appendingPathComponent("Contents")
  let src = Bundle.main.resourceURL!
  try fm.createDirectory(at: c.appendingPathComponent("MacOS"), withIntermediateDirectories: true)
  defer { try? fm.removeItem(at: tmp) }
  try fm.createDirectory(
    at: c.appendingPathComponent("Resources"), withIntermediateDirectories: false)
  try fm.copyItem(
    at: src.appendingPathComponent("Line"), to: c.appendingPathComponent("MacOS/Line"))
  try fm.copyItem(
    at: src.appendingPathComponent("Line.icns"), to: c.appendingPathComponent("Resources/Line.icns")
  )
  let info: Tile = [
    "CFBundleIdentifier": line(i), "CFBundleName": "Divider \(i)", "CFBundleExecutable": "Line",
    "CFBundlePackageType": "APPL", "CFBundleIconFile": "Line.icns", "CFBundleVersion": "3",
    "LSUIElement": true,
  ]
  try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0).write(
    to: c.appendingPathComponent("Info.plist"))
  try run("/usr/bin/codesign", ["--force", "--sign", "-", tmp.path])
  try fm.moveItem(at: tmp, to: u)
  return u
}
func free(_ tiles: [Tile]) -> Int {
  let used = Set(tiles.map(id))
  var n = 1
  while used.contains(line(n)) { n += 1 }
  return n
}
func tile(_ i: Int, _ u: URL) -> Tile {
  [
    "tile-type": "file-tile",
    "tile-data": [
      "file-data": ["_CFURLString": u.absoluteString, "_CFURLStringType": 15],
      "file-label": "Divider \(i)", "bundle-identifier": line(i), "file-type": 41,
    ],
  ]
}

let chinese = Locale.preferredLanguages.first?.hasPrefix("zh") == true
func tr(_ en: String, _ zh: String) -> String { chinese ? zh : en }

func test() throws {
  let tmp = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
  defer { try? fm.removeItem(at: tmp) }
  let u = try prepare(1, at: tmp)
  try run("/usr/bin/codesign", ["--verify", "--strict", u.path])
  precondition(Bundle(url: u)?.bundleIdentifier == line(1))
  let reused = try prepare(1, at: tmp)
  precondition(reused == u)
  let a = tile(1, u)
  let b = tile(2, tmp)
  let c = tile(3, tmp)
  precondition(free([]) == 1 && free([a, b, c]) == 4 && free([c, a]) == 2)
  precondition(id(a) == line(1))
  try run(u.appendingPathComponent("Contents/MacOS/Line").path, [])
  print("Passed: placeholder signature, execution, identity, reuse and gap selection")
}

func addDivider() throws {
  let old = items()
  guard CFPreferencesCopyAppValue(key, dock) is [Tile] else { throw CocoaError(.fileReadUnknown) }
  let i = free(old)
  let legacy = dir.appendingPathComponent("分隔线\(i).app", isDirectory: true)
  let u: URL
  if Bundle(url: legacy)?.bundleIdentifier == line(i) {
    u = legacy
  } else {
    u = try prepare(i, at: dir)
  }
  guard
    let image = NSImage(contentsOf: Bundle.main.resourceURL!.appendingPathComponent("Line.icns")),
    NSWorkspace.shared.setIcon(image, forFile: u.path, options: [])
  else { throw CocoaError(.fileWriteUnknown) }
  // Avoid overwriting a rearrangement made while the helper was being built.
  guard (old as NSArray).isEqual(to: items()) else { throw CocoaError(.fileWriteFileExists) }
  let next = old + [tile(i, u)]
  CFPreferencesSetAppValue(key, next as CFArray, dock)
  guard CFPreferencesAppSynchronize(dock), items().contains(where: { id($0) == line(i) }) else {
    throw CocoaError(.fileWriteUnknown)
  }
  try run("/usr/bin/killall", ["-u", NSUserName(), "Dock"])
  Thread.sleep(forTimeInterval: 1.5)
  // Best effort only. macOS may still show placeholders in Spotlight.
  try? run(
    "/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister",
    ["-u", u.path])
}

if CommandLine.arguments.contains("--test") {
  do {
    try test()
    exit(0)
  } catch {
    print(error)
    exit(1)
  }
}
_ = NSApplication.shared
while true {
  let count = items().filter { id($0).hasPrefix("local.bilical.DockDividers.line") }.count
  let title = tr("Dock dividers: \(count)", "程序坞分隔线 · 已有 \(count) 条")
  let message = tr(
    "Adding a divider briefly restarts the Dock. Look for a line after your last pinned app.\n\nDrag it between apps to move it, or out of the Dock to remove it.",
    "添加时程序坞会短暂重启。新竖线位于最后一个固定 App 右侧。\n\n拖动竖线调整位置，拖出程序坞即可移除。")
  guard alert(title, message, [tr("Add divider", "添加一条"), tr("Done", "完成")]) == 0 else { break }
  do { try addDivider() } catch {
    _ = alert(
      tr("Check your Dock before retrying", "请先检查程序坞再重试"), error.localizedDescription,
      [tr("Close", "关闭")])
    break
  }
}
