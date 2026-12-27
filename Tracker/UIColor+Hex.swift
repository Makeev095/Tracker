import UIKit

extension UIColor {
    var hexString: String {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return String(
            format: "#%02X%02X%02X",
            Int(red * 255),
            Int(green * 255),
            Int(blue * 255)
        )
    }

    convenience init?(hexString: String) {
        var hex = hexString.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        if hex.count == 6 {
            hex.append("FF")
        }
        guard hex.count == 8, let value = UInt64(hex, radix: 16) else { return nil }
        self.init(
            red: CGFloat((value & 0xFF000000) >> 24) / 255,
            green: CGFloat((value & 0x00FF0000) >> 16) / 255,
            blue: CGFloat((value & 0x0000FF00) >> 8) / 255,
            alpha: CGFloat(value & 0x000000FF) / 255
        )
    }
}
