import AVFoundation
import AppKit
import QuartzCore

// usage: adtool <spec.json> <out.mp4>
struct Segment: Decodable { let start: Double; let end: Double; var speed: Double? }   // speed 3 = three times faster
struct Caption: Decodable { let from: Double; let to: Double; let text: String }   // output timeline seconds
/// Moves closer: the whole phone grows (up to about 1.45, the frame's width) around height y (0-1) of its screen.
/// Its top stays below the caption and its bottom runs off the frame. Scale 1 is back to normal.
struct Zoom: Decodable { let at: Double; let scale: Double; let y: Double; var dur: Double? }
/// Fades the backdrop to a colour ("#RRGGBB") from this time on.
struct Backdrop: Decodable { let at: Double; let color: String }
struct Spec: Decodable {
    let source: String; let segments: [Segment]; let captions: [Caption]; let icon: String
    var zooms: [Zoom]?; var backdrops: [Backdrop]?; var tagline: String?
}

func hex(_ s: String) -> CGColor {
    let v = Int(s.dropFirst(), radix: 16)!
    return CGColor(red: CGFloat(v >> 16 & 255) / 255, green: CGFloat(v >> 8 & 255) / 255, blue: CGFloat(v & 255) / 255, alpha: 1)
}

let args = CommandLine.arguments
let spec = try! JSONDecoder().decode(Spec.self, from: Data(contentsOf: URL(fileURLWithPath: args[1])))
let outURL = URL(fileURLWithPath: args[2])

let W: CGFloat = 1080, H: CGFloat = 1920
let phoneH: CGFloat = 1480
let endCard = 3.0
let bg = CGColor(red: 0.957, green: 0.937, blue: 0.902, alpha: 1)      // warm paper
let navy = CGColor(red: 0.118, green: 0.137, blue: 0.251, alpha: 1)
let accent = CGColor(red: 0.98, green: 0.55, blue: 0.12, alpha: 1)
let highlight = CGColor(red: 0.80, green: 0.33, blue: 0.0, alpha: 1)   // darker orange: readable on paper

let asset = AVURLAsset(url: URL(fileURLWithPath: spec.source))
let sem = DispatchSemaphore(value: 0)
var srcTrack: AVAssetTrack!
var natural = CGSize.zero
var srcRange = CMTimeRange.zero
Task {
    srcTrack = try! await asset.loadTracks(withMediaType: .video).first!
    natural = try! await srcTrack.load(.naturalSize)
    srcRange = try! await srcTrack.load(.timeRange)
    sem.signal()
}
sem.wait()

let comp = AVMutableComposition()
let track = comp.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!
var cursor = CMTime.zero
let ts: CMTimeScale = 600
for seg in spec.segments {
    // Recordings can be a little shorter than planned: stay inside the footage
    let srcEnd = srcRange.end.seconds - 0.05
    let range = CMTimeRange(start: CMTime(seconds: min(seg.start, srcEnd), preferredTimescale: ts),
                            end: CMTime(seconds: min(seg.end, srcEnd), preferredTimescale: ts))
    guard range.duration.seconds > 0.1 else { continue }
    try! track.insertTimeRange(range, of: srcTrack, at: cursor)
    let length = CMTime(seconds: range.duration.seconds / (seg.speed ?? 1), preferredTimescale: ts)
    if seg.speed != nil { track.scaleTimeRange(CMTimeRange(start: cursor, duration: range.duration), toDuration: length) }
    cursor = cursor + length
}
let videoEnd = cursor.seconds
// Real frames under the end card (empty time isn't written to the file): hold the last bit of footage
let lastSeg = spec.segments.last!
let holdStart = CMTime(seconds: min(lastSeg.end, srcRange.end.seconds - 0.05) - 0.1, preferredTimescale: ts)
let holdRange = CMTimeRange(start: holdStart, duration: CMTime(seconds: 0.1, preferredTimescale: ts))
try! track.insertTimeRange(holdRange, of: srcTrack, at: cursor)
track.scaleTimeRange(CMTimeRange(start: cursor, duration: holdRange.duration),
                     toDuration: CMTime(seconds: endCard, preferredTimescale: ts))
let total = CMTime(seconds: videoEnd + endCard, preferredTimescale: ts)

// Phone placement
let scale = phoneH / natural.height
let phoneW = natural.width * scale
let phoneX = (W - phoneW) / 2
let phoneY: CGFloat = H - phoneH - 70        // from top (bottom margin 70)

let instruction = AVMutableVideoCompositionInstruction()
instruction.timeRange = CMTimeRange(start: .zero, duration: total)
instruction.backgroundColor = bg
let layerInstr = AVMutableVideoCompositionLayerInstruction(assetTrack: track)
layerInstr.setTransform(CGAffineTransform(scaleX: scale, y: scale)
    .concatenating(CGAffineTransform(translationX: phoneX, y: phoneY)), at: .zero)
// Zooms: eased steps. The footage and the phone's outline move together.
struct Shot {
    var scale: CGFloat, top: CGFloat      // footage: scale on the phone's size, y of its top edge
    var bottom: CGFloat                   // bottom edge of the outline
    static func mix(_ a: Shot, _ b: Shot, _ t: CGFloat) -> Shot {
        Shot(scale: a.scale + (b.scale - a.scale) * t, top: a.top + (b.top - a.top) * t, bottom: a.bottom + (b.bottom - a.bottom) * t)
    }
    var transform: CGAffineTransform {
        CGAffineTransform(scaleX: scale * phoneH / natural.height, y: scale * phoneH / natural.height)
            .concatenating(CGAffineTransform(translationX: (W - phoneW * scale) / 2, y: top))
    }
    var outline: CGRect { CGRect(x: (W - phoneW * scale) / 2, y: phoneY, width: phoneW * scale, height: bottom - phoneY) }
}
func shot(_ z: Zoom) -> Shot {
    guard z.scale > 1.05 else { return Shot(scale: 1, top: phoneY, bottom: phoneY + phoneH) }
    let height = phoneH * z.scale
    let top = (phoneY + H) / 2 - z.y * height
    return Shot(scale: z.scale, top: min(phoneY, max(top, H + 100 - height)), bottom: H + 100)
}
struct Move { let at: Double, dur: Double, steps: [Shot] }
var moves: [Move] = []
var shotNow = Shot(scale: 1, top: phoneY, bottom: phoneY + phoneH)
for z in (spec.zooms ?? []).sorted(by: { $0.at < $1.at }) {
    let next = shot(z), steps = 16, dur = z.dur ?? 0.8
    let shots = (0...steps).map { i -> Shot in
        let t = CGFloat(i) / CGFloat(steps)
        return Shot.mix(shotNow, next, t * t * (3 - 2 * t))
    }
    for i in 0..<steps {
        let a = CMTime(seconds: z.at + dur * Double(i) / Double(steps), preferredTimescale: ts)
        let b = CMTime(seconds: z.at + dur * Double(i + 1) / Double(steps), preferredTimescale: ts)
        layerInstr.setTransformRamp(fromStart: shots[i].transform, toEnd: shots[i + 1].transform, timeRange: CMTimeRange(start: a, end: b))
    }
    moves.append(Move(at: z.at, dur: dur, steps: shots))
    shotNow = next
}
instruction.layerInstructions = [layerInstr]

let vc = AVMutableVideoComposition()
vc.renderSize = CGSize(width: W, height: H)
vc.frameDuration = CMTime(value: 1, timescale: 30)
vc.instructions = [instruction]

// Overlay layers (top-left origin)
let parent = CALayer(); parent.frame = CGRect(x: 0, y: 0, width: W, height: H); parent.isGeometryFlipped = true
let videoLayer = CALayer(); videoLayer.frame = parent.frame
parent.addSublayer(videoLayer)

// Round the phone's corners: paint the paper colour outside a rounded rect
let phoneRect = CGRect(x: phoneX, y: phoneY, width: phoneW, height: phoneH)
let mask = CAShapeLayer(); mask.frame = parent.frame
func maskPath(_ rect: CGRect) -> CGPath {
    let path = CGMutablePath(); path.addRect(CGRect(x: 0, y: 0, width: W, height: H + 200))
    path.addRoundedRect(in: rect, cornerWidth: 64, cornerHeight: 64)
    return path
}
func rimPath(_ rect: CGRect) -> CGPath {
    CGPath(roundedRect: rect.insetBy(dx: -3, dy: -3), cornerWidth: 66, cornerHeight: 66, transform: nil)
}
mask.path = maskPath(phoneRect); mask.fillRule = .evenOdd; mask.fillColor = bg
parent.addSublayer(mask)
var backdropNow = bg
for (i, b) in (spec.backdrops ?? []).enumerated() {
    let a = CABasicAnimation(keyPath: "fillColor")
    a.fromValue = backdropNow; a.toValue = hex(b.color); a.duration = 0.6
    a.beginTime = max(b.at, AVCoreAnimationBeginTimeAtZero)
    a.isRemovedOnCompletion = false; a.fillMode = .forwards
    mask.add(a, forKey: "backdrop\(i)")
    backdropNow = hex(b.color)
}
let rim = CAShapeLayer(); rim.frame = parent.frame
rim.path = rimPath(phoneRect)
rim.fillColor = nil; rim.strokeColor = navy.copy(alpha: 0.85); rim.lineWidth = 6
parent.addSublayer(rim)
for (i, move) in moves.enumerated() {
    for (layer, path) in [(mask, maskPath), (rim, rimPath)] {
        let a = CAKeyframeAnimation(keyPath: "path")
        a.values = move.steps.map { path($0.outline) }
        a.calculationMode = .linear
        a.duration = move.dur
        a.beginTime = max(move.at, AVCoreAnimationBeginTimeAtZero)
        a.isRemovedOnCompletion = false; a.fillMode = .forwards
        layer.add(a, forKey: "move\(i)")
    }
}

func fade(_ layer: CALayer, from: Double, to: Double) {
    layer.opacity = 0
    let a = CAKeyframeAnimation(keyPath: "opacity")
    let total = videoEnd + endCard
    let f = 0.18
    let to = min(to, total)
    let fadeOut = to >= total ? to : to - f
    a.values = [0, 0, 1, 1, to >= total ? 1 : 0, to >= total ? 1 : 0]
    a.keyTimes = [0, from / total, (from + f) / total, max((from + f) / total, fadeOut / total), to / total, 1].map { NSNumber(value: min(1, $0)) }
    a.duration = total
    a.beginTime = AVCoreAnimationBeginTimeAtZero
    a.isRemovedOnCompletion = false
    a.fillMode = .both
    layer.add(a, forKey: "fade")
}

/// Text drawn into an image (CATextLayer renders blank during export).
func textLayer(_ text: String, size: CGFloat, weight: NSFont.Weight, color: CGColor, frame: CGRect) -> CALayer {
    let scale: CGFloat = 2
    let w = Int(frame.width * scale), h = Int(frame.height * scale)
    let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.scaleBy(x: scale, y: scale)
    let style = NSMutableParagraphStyle(); style.alignment = .center; style.lineSpacing = 2
    // *Words between stars* are drawn in the highlight colour
    let str = NSMutableAttributedString()
    for (i, part) in text.components(separatedBy: "*").enumerated() {
        str.append(NSAttributedString(string: part, attributes: [
            .font: NSFont.systemFont(ofSize: size, weight: weight),
            .foregroundColor: NSColor(cgColor: i % 2 == 1 ? highlight : color)!,
            .paragraphStyle: style]))
    }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    let bounds = str.boundingRect(with: CGSize(width: frame.width, height: frame.height), options: [.usesLineFragmentOrigin])
    // Vertically centred
    let y = (frame.height - bounds.height) / 2
    str.draw(with: CGRect(x: 0, y: y, width: frame.width, height: bounds.height), options: [.usesLineFragmentOrigin])
    NSGraphicsContext.restoreGraphicsState()
    let layer = CALayer()
    layer.frame = frame
    layer.contents = ctx.makeImage()
    layer.contentsGravity = .resize
    return layer
}

for cap in spec.captions {
    let box = CALayer()
    box.frame = CGRect(x: 60, y: 70, width: W - 120, height: phoneY - 100)
    let t = textLayer(cap.text, size: 72, weight: .heavy, color: navy, frame: CGRect(x: 0, y: 0, width: box.frame.width, height: box.frame.height))
    box.addSublayer(t)
    parent.addSublayer(box)
    fade(box, from: cap.from, to: min(cap.to, videoEnd))
    // A small pop as it appears
    let pop = CASpringAnimation(keyPath: "transform.scale")
    pop.fromValue = 0.86; pop.toValue = 1; pop.damping = 13; pop.stiffness = 190; pop.duration = pop.settlingDuration
    pop.beginTime = max(cap.from, AVCoreAnimationBeginTimeAtZero)
    pop.isRemovedOnCompletion = false; pop.fillMode = .both
    box.add(pop, forKey: "pop")
}

// End card
let card = CALayer(); card.frame = parent.frame; card.backgroundColor = navy
if let img = NSImage(contentsOfFile: spec.icon), let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) {
    let icon = CALayer(); icon.contents = cg
    icon.frame = CGRect(x: (W - 320) / 2, y: 560, width: 320, height: 320)
    icon.cornerRadius = 72; icon.masksToBounds = true
    card.addSublayer(icon)
}
card.addSublayer(textLayer("Habitizer", size: 110, weight: .heavy, color: CGColor(gray: 1, alpha: 1),
                           frame: CGRect(x: 40, y: 930, width: W - 80, height: 140)))
card.addSublayer(textLayer(spec.tagline ?? "Habits, focus and moods in one calm app", size: 44, weight: .medium,
                           color: CGColor(gray: 1, alpha: 0.75), frame: CGRect(x: 80, y: 1080, width: W - 160, height: 130)))
let pill = CALayer(); pill.frame = CGRect(x: (W - 640) / 2, y: 1260, width: 640, height: 120)
pill.backgroundColor = accent; pill.cornerRadius = 60
pill.addSublayer(textLayer("Free on the App Store", size: 48, weight: .bold, color: CGColor(gray: 1, alpha: 1),
                           frame: CGRect(x: 0, y: 30, width: 640, height: 70)))
card.addSublayer(pill)
parent.addSublayer(card)
fade(card, from: videoEnd - 0.1, to: videoEnd + endCard)

vc.animationTool = AVVideoCompositionCoreAnimationTool(postProcessingAsVideoLayer: videoLayer, in: parent)

try? FileManager.default.removeItem(at: outURL)
let export = AVAssetExportSession(asset: comp, presetName: AVAssetExportPresetHighestQuality)!
export.videoComposition = vc
export.outputURL = outURL
export.outputFileType = .mp4
let done = DispatchSemaphore(value: 0)
export.exportAsynchronously { done.signal() }
done.wait()
print(export.status == .completed ? "OK \(outURL.lastPathComponent) \(String(format: "%.1f", videoEnd + endCard))s" : "FAIL \(String(describing: export.error))")
