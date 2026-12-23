import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers

@testable import Bisquit_Host

struct ImageProvenanceTests {
    @Test(arguments: [
        ("trainedAlgorithmicMedia", true),
        ("compositeWithTrainedAlgorithmicMedia", true),
        ("digitalCapture", false)
    ])
    func `digital source type decides the AI tag`(sourceType: String, expected: Bool) async throws {
        let url = try makeImage(sourceType: sourceType)
        defer { try? FileManager.default.removeItem(at: url) }
        
        let provenance = await ImageProvenance.read(from: url)
        #expect(provenance.hasAITag == expected)
    }
    
    @Test
    func `untagged image has no provenance`() async throws {
        let url = try makeImage(sourceType: nil)
        defer { try? FileManager.default.removeItem(at: url) }
        
        #expect(await !ImageProvenance.read(from: url).hasAITag)
    }
    
    @Test
    func `non-image file has no provenance`() async throws {
        let url = URL.temporaryDirectory.appending(path: "\(UUID().uuidString).jar")
        try Data("trainedAlgorithmicMedia".utf8).write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }
        
        #expect(await !ImageProvenance.read(from: url).hasAITag)
    }
    
    private func makeImage(sourceType: String?) throws -> URL {
        let context = try #require(CGContext(
            data: nil,
            width: 8,
            height: 8,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ))
        let image = try #require(context.makeImage())
        let metadata = CGImageMetadataCreateMutable()
        
        if let sourceType {
            let namespace = "http://iptc.org/std/Iptc4xmpExt/2008-02-29/" as CFString
            let prefix = "Iptc4xmpExt" as CFString
            CGImageMetadataRegisterNamespaceForPrefix(metadata, namespace, prefix, nil)
            
            let value = "http://cv.iptc.org/newscodes/digitalsourcetype/\(sourceType)" as CFString
            #expect(CGImageMetadataSetValueWithPath(metadata, nil, "Iptc4xmpExt:DigitalSourceType" as CFString, value))
        }
        
        let url = URL.temporaryDirectory.appending(path: "\(UUID().uuidString).jpg")
        let destination = try #require(CGImageDestinationCreateWithURL(url as CFURL, UTType.jpeg.identifier as CFString, 1, nil))
        CGImageDestinationAddImageAndMetadata(destination, image, metadata, nil)
        try #require(CGImageDestinationFinalize(destination))
        return url
    }
}
