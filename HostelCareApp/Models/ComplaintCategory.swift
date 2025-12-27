import SwiftUI

enum ComplaintCategory: String, Codable, CaseIterable, Identifiable {
    case maintenance
    case cleanliness
    case waterSupply = "Water Supply"
    case security
    case noise
    case electrical
    case other
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .maintenance: return "wrench.and.screwdriver"
        case .cleanliness: return "sparkles"
        case .waterSupply: return "drop.fill"
        case .security: return "shield.fill"
        case .noise: return "speaker.wave.3.fill"
        case .electrical: return "bolt.fill"
        case .other: return "questionmark.circle"
        }
    }
}
