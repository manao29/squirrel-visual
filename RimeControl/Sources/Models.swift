import Foundation
import SwiftUI

struct RimeStatePayload: Codable {
    var rimeDir: String
    var activeSchema: String
    var style: SquirrelStyleConfig
    var themes: [ThemeInfo]
    var liur: LiurConfig
    var defaults: DefaultsConfig
    var backups: [String]
}

struct SquirrelStyleConfig: Codable, Equatable {
    var lightScheme: String
    var darkScheme: String
    var candidateListLayout: String
    var candidateFormat: String
    var inlinePreedit: Bool
    var fontFace: String
    var fontPoint: Int
    var labelFontPoint: Int
    var cornerRadius: Int
    var hilitedCornerRadius: Int
    var borderHeight: Int
    var borderWidth: Int
    var shadowSize: Int
    var translucency: Bool
    var showPaging: Bool
    var showNotificationsWhen: String
}

struct ThemeInfo: Codable, Identifiable, Equatable {
    var id: String
    var name: String
    var author: String
    var backColor: String
    var borderColor: String?
    var candidateTextColor: String
    var labelColor: String
    var commentTextColor: String
    var textColor: String
    var hilitedTextColor: String
    var hilitedBackColor: String?
    var hilitedCandidateBackColor: String
    var hilitedCandidateTextColor: String
    var hilitedCandidateLabelColor: String
    var hilitedCommentTextColor: String
    var cornerRadius: Int?
    var hilitedCornerRadius: Int?
    var shadowSize: Int?
    var borderHeight: Int?
    var borderWidth: Int?
    var layout: String?
    var inlinePreedit: Bool?
    var fontFace: String?
    var fontPoint: Int?
    var labelFontPoint: Int?
    var candidateFormat: String?
    var translucency: Bool?
    var showPaging: Bool?
    var isCustom: Bool
}

struct LiurConfig: Codable, Equatable {
    var enableCompletion: Bool
    var simplifierTips: String // "none" | "char" | "all"
    var liuW2cDefault: Bool
    var extendedCharsetDefault: Bool
    var simplificationDefault: Bool
    var zhTwDefault: Bool
}

struct SchemaItem: Codable, Identifiable, Equatable {
    var id: String
    var name: String
}

struct DefaultsConfig: Codable, Equatable {
    var pageSize: Int
    var alternativeSelectKeys: String
    var enabledSchemas: [String]
    var availableSchemas: [SchemaItem]
    var shiftLBehavior: String
    var shiftRBehavior: String
    var capsLockBehavior: String
}

struct WritePayload: Codable {
    var style: SquirrelStyleConfig
    var liur: LiurConfig
    var defaults: DefaultsConfig
    var applyStyleToActiveTheme: Bool
}

struct WriteResponse: Codable {
    var ok: Bool
    var backupId: String?
    var restored: String?
    var error: String?
}

extension Color {
    /// Parses Squirrel hex colors in 0xBBGGRR or 0xAABBGGRR order into SwiftUI Color.
    static func fromSquirrelHex(_ hex: String?, fallback: Color = .clear) -> Color {
        guard let raw = hex?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return fallback
        }
        let cleaned = raw
            .replacingOccurrences(of: "0x", with: "")
            .replacingOccurrences(of: "0X", with: "")
            .replacingOccurrences(of: "#", with: "")
        guard let value = UInt64(cleaned, radix: 16) else {
            return fallback
        }
        let a: Double
        let b: Double
        let g: Double
        let r: Double
        if cleaned.count > 6 {
            a = Double((value >> 24) & 0xFF) / 255.0
            b = Double((value >> 16) & 0xFF) / 255.0
            g = Double((value >> 8) & 0xFF) / 255.0
            r = Double(value & 0xFF) / 255.0
        } else {
            a = 1.0
            b = Double((value >> 16) & 0xFF) / 255.0
            g = Double((value >> 8) & 0xFF) / 255.0
            r = Double(value & 0xFF) / 255.0
        }
        return Color(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}
