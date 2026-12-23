import Foundation
import ImageIO

/// Provenance metadata found in an image. A missing value doesn't prove anything about the image
nonisolated struct ImageProvenance: Equatable {
    var hasAITag = false

    @concurrent
    static func read(from url: URL) async -> ImageProvenance {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else {
            return ImageProvenance()
        }

        return ImageProvenance(hasAITag: hasAITag(source))
    }

    /// Reads the IPTC tag that AI tools add next to the watermark. The SynthID watermark itself has no public detection API
    private static func hasAITag(_ source: CGImageSource) -> Bool {
        guard
            let metadata = CGImageSourceCopyMetadataAtIndex(source, 0, nil),
            let sourceType = CGImageMetadataCopyStringValueWithPath(
                metadata,
                nil,
                "Iptc4xmpExt:DigitalSourceType" as CFString
            ) as String?
        else {
            return false
        }

        // Also matches compositeWithTrainedAlgorithmicMedia, which marks AI edits
        return sourceType.lowercased().contains("trainedalgorithmicmedia")
    }
}
