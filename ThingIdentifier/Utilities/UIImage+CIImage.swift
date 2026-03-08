import UIKit
import CoreImage

extension UIImage {
    /// Returns a CIImage, preferring the native ciImage property,
    /// falling back to creating one from cgImage.
    var bestCIImage: CIImage? {
        if let ci = ciImage { return ci }
        if let cg = cgImage { return CIImage(cgImage: cg) }
        return nil
    }
}
