import Foundation

// MARK: - Enums

enum MembershipTier: String, Codable, CaseIterable {
    case membership = "membership"
    case fullMaintenance = "full_maintenance"

    var displayName: String {
        switch self {
        case .membership: return "Membership"
        case .fullMaintenance: return "Full Maintenance"
        }
    }
}

enum MemberStatus: String, Codable {
    case lead, active, inactive
}

enum VisitType: String, Codable {
    case quarterly, serviceRequest = "service_request", followUp = "follow_up"

    var displayName: String {
        switch self {
        case .quarterly: return "Quarterly"
        case .serviceRequest: return "Service Request"
        case .followUp: return "Follow-up"
        }
    }
}

enum VisitStatus: String, Codable {
    case scheduled, inProgress = "in_progress", complete, published
}

enum SystemStatus: String, Codable {
    case good, monitor, attentionNeeded = "attention_needed"

    var displayName: String {
        switch self {
        case .good: return "Good"
        case .monitor: return "Monitor"
        case .attentionNeeded: return "Attention Needed"
        }
    }
}

enum HomeSystem: String, Codable, CaseIterable {
    case hvac, plumbing, electrical, roof, exterior, interior, appliances, security, foundation, landscaping

    var displayName: String { rawValue.capitalized }

    var icon: String {
        switch self {
        case .hvac: return "thermometer.medium"
        case .plumbing: return "drop.fill"
        case .electrical: return "bolt.fill"
        case .roof: return "house.fill"
        case .exterior: return "building.2.fill"
        case .interior: return "sofa.fill"
        case .appliances: return "washer.fill"
        case .security: return "lock.shield.fill"
        case .foundation: return "square.stack.3d.up.fill"
        case .landscaping: return "leaf.fill"
        }
    }
}

enum Season: String, Codable, CaseIterable {
    case spring, summer, fall, winter, all
}

// Foreman addition: H-task vs contractor distinction
enum PerformerType: String, Codable {
    case handyman = "H"       // HOME Mx crew does it
    case contractor = "X"     // Licensed contractor required

    var displayName: String {
        switch self {
        case .handyman: return "HOME Mx"
        case .contractor: return "Contractor"
        }
    }
}

enum ServicePriority: String, Codable {
    case nextVisit = "next_visit", soon, urgent
}

enum ServiceRequestStatus: String, Codable {
    case new, acknowledged, inProgress = "in_progress", resolved
}

enum LeadStatus: String, Codable {
    case new, contacted, assessed, converted, outOfArea = "out_of_area"
}

enum ReferralStatus: String, Codable {
    case invited, assessed, converted
}

enum DocumentCategory: String, Codable, CaseIterable {
    case warranty, manual, permit, report, other

    var displayName: String { rawValue.capitalized }
}

enum TimeEntryType: String, Codable {
    case geofence, manualStart = "manual_start", manualEnd = "manual_end"
}

enum RouteStatus: String, Codable {
    case pending, enRoute = "en_route", active, complete
}

// MARK: - Core Models

struct Property: Codable, Identifiable {
    let id: UUID
    var memberId: UUID
    var address: String
    var city: String
    var state: String
    var zip: String
    var lat: Double
    var long: Double
    var geofenceRadiusMeters: Int
    var photoUrl: String?
    var squareFootage: String?
    var yearBuilt: String?
    var hasPool: Bool
    var hasSeptic: Bool
    var createdAt: Date
    var activatedAt: Date?
    var regionId: UUID?  // Franchise scalability
}

struct Member: Codable, Identifiable {
    let id: UUID
    var firstName: String
    var lastName: String
    var email: String
    var phone: String
    var membershipTier: MembershipTier
    var status: MemberStatus
    var referralCode: String?
    var guestScore: Int?  // Preserved baseline from quiz
    var referredByMemberId: UUID?
    var createdAt: Date
    var activatedAt: Date?
    var regionId: UUID?

    var fullName: String { "\(firstName) \(lastName)" }
}

struct Technician: Codable, Identifiable {
    let id: UUID
    var firstName: String
    var lastName: String
    var email: String
    var phone: String
    var role: String
    var status: String  // active / inactive
    var createdAt: Date
}

struct Visit: Codable, Identifiable {
    let id: UUID
    var propertyId: UUID
    var technicianId: UUID?
    var visitType: VisitType
    var scheduledDate: Date
    var arrivedAt: Date?
    var completedAt: Date?
    var overallScore: Int?
    var status: VisitStatus
    var createdAt: Date
}

struct ChecklistTask: Codable, Identifiable {
    let id: UUID
    var name: String
    var system: HomeSystem
    var season: Season
    var performerType: PerformerType  // Foreman #3: H vs X distinction
    var isRequired: Bool
    var frequency: String?
    var isActive: Bool
}

struct VisitTask: Codable, Identifiable {
    let id: UUID
    var visitId: UUID
    var taskId: UUID
    var completed: Bool
    var technicianNote: String?
    var completedAt: Date?
    var technicianId: UUID?
}

struct Photo: Codable, Identifiable {
    let id: UUID
    var visitId: UUID
    var visitTaskId: UUID?
    var serviceRequestId: UUID?
    var propertyId: UUID
    var technicianId: UUID
    var storageUrl: String
    var takenAt: Date
    var lat: Double        // GPS metadata required
    var long: Double
    var caption: String?
}

struct ReportCard: Codable, Identifiable {
    let id: UUID
    var visitId: UUID
    var propertyId: UUID
    var overallScore: Int
    var status: String  // draft / published (admin publishes)
    var publishedAt: Date?
}

struct SystemScore: Codable, Identifiable {
    let id: UUID
    var reportCardId: UUID
    var system: HomeSystem
    var score: Int
    var status: SystemStatus
    var technicianNote: String?
}

struct ServiceRequest: Codable, Identifiable {
    let id: UUID
    var propertyId: UUID
    var memberId: UUID
    var assignedTechnicianId: UUID?
    var description: String
    var priority: ServicePriority
    var status: ServiceRequestStatus
    var resolutionNote: String?
    var submittedAt: Date
    var acknowledgedAt: Date?
    var resolvedAt: Date?
    var photoUrl: String?
}

struct TimeEntry: Codable, Identifiable {
    let id: UUID
    var technicianId: UUID
    var propertyId: UUID
    var clockInAt: Date
    var clockOutAt: Date?
    var durationSeconds: Int?
    var clockInLat: Double    // GPS at capture
    var clockInLong: Double
    var clockOutLat: Double?
    var clockOutLong: Double?
    var entryType: TimeEntryType
    var notes: String?
}

struct Lead: Codable, Identifiable {
    let id: UUID
    var firstName: String
    var email: String
    var phone: String?
    var zip: String
    var quizAnswers: [String: String]
    var guestScore: Int
    var riskAreas: [RiskArea]
    var bookingRequested: Bool
    var status: LeadStatus
    var contactedAt: Date?
    var createdAt: Date
}

struct RiskArea: Codable {
    var system: String
    var riskLevel: String  // high / moderate / low
    var explanation: String
}

struct Referral: Codable, Identifiable {
    let id: UUID
    var referrerMemberId: UUID
    var referredEmail: String
    var referredMemberId: UUID?
    var status: ReferralStatus
    var createdAt: Date
    var convertedAt: Date?
}

struct HMDocument: Codable, Identifiable {
    let id: UUID
    var propertyId: UUID
    var name: String
    var category: DocumentCategory
    var storageUrl: String
    var uploadedBy: String  // "admin" / "member"
    var uploadedAt: Date
}

struct NotificationLog: Codable, Identifiable {
    let id: UUID
    var recipientId: UUID
    var recipientType: String  // "member" / "technician"
    var triggerEvent: String
    var sentAt: Date
    var readAt: Date?
}

// Foreman #1: Builder warranty data model
struct Builder: Codable, Identifiable {
    let id: UUID
    var companyName: String
    var contactName: String?
    var phone: String?
    var email: String?
    var regionId: UUID?
    var createdAt: Date
}

struct BuilderWarranty: Codable, Identifiable {
    let id: UUID
    var builderId: UUID
    var propertyId: UUID
    var warrantyYears: Int  // 1, 2, or 10
    var startDate: Date
    var endDate: Date
    var builderPaidSubscription: Bool  // Builder pays for member's HOME Mx
    var complianceDocUrl: String?
    var createdAt: Date
}

// MARK: - Route Entry (for tech daily view)

struct RouteEntry: Identifiable {
    let id: UUID
    var memberName: String
    var address: String
    var scheduledTime: String
    var status: RouteStatus
    var propertyId: UUID
    var visitId: UUID?
}
