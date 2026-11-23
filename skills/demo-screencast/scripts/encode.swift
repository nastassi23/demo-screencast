// swift encode.swift <framesdir> <out.mp4> [fps=30] [bitrate=24000000]
// Resamples frames (index.json, stage ms) to a constant fps and writes H.264 MP4.
import Foundation
import AVFoundation
import CoreImage
import ImageIO
let a = CommandLine.arguments
let dir = URL(fileURLWithPath: a[1]), outURL = URL(fileURLWithPath: a[2])
let fps = a.count > 3 ? Int32(a[3])! : 30, bitrate = a.count > 4 ? Int(a[4])! : 24_000_000
struct F: Decodable { let t: Double; let name: String?; let end: Bool? }
let idx = try JSONDecoder().decode([F].self, from: Data(contentsOf: dir.appendingPathComponent("index.json")))
let frames = idx.filter { $0.name != nil }; let endT = idx.last!.t
func load(_ n: String) -> CGImage { let s = CGImageSourceCreateWithURL(dir.appendingPathComponent(n) as CFURL, nil)!; return CGImageSourceCreateImageAtIndex(s, 0, nil)! }
let first = load(frames[0].name!); let W = first.width, H = first.height
try? FileManager.default.removeItem(at: outURL)
let w = try AVAssetWriter(outputURL: outURL, fileType: .mp4)
let inp = AVAssetWriterInput(mediaType: .video, outputSettings: [AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: W, AVVideoHeightKey: H,
  AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: bitrate, AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel, AVVideoMaxKeyFrameIntervalKey: Int(fps) * 2]])
inp.expectsMediaDataInRealTime = false
let ad = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: inp, sourcePixelBufferAttributes: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA, kCVPixelBufferWidthKey as String: W, kCVPixelBufferHeightKey as String: H])
w.add(inp); w.startWriting(); w.startSession(atSourceTime: .zero)
let n = Int(endT / 1000 * Double(fps)); var j = 0; var cache: (String, CVPixelBuffer)? = nil
for k in 0..<n {
  let t = Double(k) * 1000 / Double(fps)
  while j + 1 < frames.count && abs(frames[j + 1].t - t) <= abs(frames[j].t - t) { j += 1 }
  let name = frames[j].name!
  var pb: CVPixelBuffer
  if let c = cache, c.0 == name { pb = c.1 } else {
    var p: CVPixelBuffer?; CVPixelBufferPoolCreatePixelBuffer(nil, ad.pixelBufferPool!, &p); pb = p!
    CVPixelBufferLockBaseAddress(pb, [])
    let ctx = CGContext(data: CVPixelBufferGetBaseAddress(pb), width: W, height: H, bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(pb), space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)!
    ctx.draw(load(name), in: CGRect(x: 0, y: 0, width: W, height: H)); CVPixelBufferUnlockBaseAddress(pb, []); cache = (name, pb)
  }
  while !inp.isReadyForMoreMediaData { usleep(2000) }
  ad.append(pb, withPresentationTime: CMTime(value: CMTimeValue(k), timescale: fps))
}
inp.markAsFinished(); let sem = DispatchSemaphore(value: 0); w.finishWriting { sem.signal() }; sem.wait()
print("wrote", outURL.path, W, "x", H, n, "frames", String(format: "%.1f s", Double(n) / Double(fps)), w.status == .completed ? "ok" : "FAILED \(String(describing: w.error))")
