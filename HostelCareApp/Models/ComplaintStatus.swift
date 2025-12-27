import SwiftUI

enum ComplaintStatus: String, Codable, CaseIterable {
    case submitted
    case underReview = "Under Review"
    case assigned
    case inProgress = "In Progress"
    case resolved
    
    var color: Color {
        switch self {
        case .submitted: return .gray
        case .underReview: return .brandSecondary
        case .assigned: return .statusInfo
        case .inProgress: return .statusWarning
        case .resolved: return .statusSuccess
        }
    }
    
    var icon: String {
        switch self {
        case .submitted: return "tray.and.arrow.up"
        case .underReview: return "eye"
        case .assigned: return "person.badge.plus"
        case .inProgress: return "hammer"
        case .resolved: return "checkmark.circle"
        }
    }
}
