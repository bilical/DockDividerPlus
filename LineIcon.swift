import Cocoa

for n in [16, 32, 128, 256, 512] {
  for k in [1, 2] {
    let s = n * k
    let f = CGFloat(s)
    let rep = NSBitmapImageRep(
      bitmapDataPlanes: nil, pixelsWide: s, pixelsHigh: s, bitsPerSample: 8, samplesPerPixel: 4,
      hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    let g = NSGraphicsContext(bitmapImageRep: rep)!.cgContext
    g.clear(CGRect(x: 0, y: 0, width: f, height: f))
    let w = max(1, round(f * 0.03125))
    g.setFillColor(gray: 0.07, alpha: 0.60)
    g.fill(
      CGRect(x: floor((f - w) / 2), y: round(f * 0.04), width: w, height: f - 2 * round(f * 0.04)))
    let name = "Line.iconset/icon_\(n)x\(n)" + (k == 2 ? "@2x" : "") + ".png"
    try rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: name))
  }
}
