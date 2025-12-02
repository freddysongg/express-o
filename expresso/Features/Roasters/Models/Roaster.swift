import Foundation

/**
 Roaster model representing a coffee roasting company.

 Captures information about coffee roasters including location,
 contact information, and verification status.

 # Database Schema

 Corresponds to the `roasters` table in Supabase:
 - Primary key: `id` (UUID)
 - Indexed on: `name`
 - Shared across all users (community database)

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct Roaster: Identifiable, Codable, Sendable {

    /**
     Unique identifier for the roaster.
     */
    let id: UUID

    /**
     Roaster company name.
     */
    let name: String

    /**
     Physical location or city.
     */
    let location: String?

    /**
     Website URL.
     */
    let websiteUrl: String?

    /**
     Instagram handle (without @ symbol).
     */
    let instagramHandle: String?

    /**
     Company description or bio.
     */
    let description: String?

    /**
     Logo image URL from Supabase storage.
     */
    let logoUrl: String?

    /**
     Whether this roaster is verified by express-o.
     */
    let isVerified: Bool

    /**
     Creation timestamp.
     */
    let createdAt: Date

    /**
     Computed Instagram URL.
     */
    var instagramUrl: String? {
        guard let handle = instagramHandle else { return nil }
        return "https://instagram.com/\(handle)"
    }

    /**
     Initializes a new roaster.

     - Parameters:
       - id: Unique identifier (default: new UUID)
       - name: Roaster name
       - location: Physical location
       - websiteUrl: Website URL
       - instagramHandle: Instagram handle
       - description: Company description
       - logoUrl: Logo image URL
       - isVerified: Verification status
       - createdAt: Creation date (default: now)
     */
    init(
        id: UUID = UUID(),
        name: String,
        location: String? = nil,
        websiteUrl: String? = nil,
        instagramHandle: String? = nil,
        description: String? = nil,
        logoUrl: String? = nil,
        isVerified: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.location = location
        self.websiteUrl = websiteUrl
        self.instagramHandle = instagramHandle
        self.description = description
        self.logoUrl = logoUrl
        self.isVerified = isVerified
        self.createdAt = createdAt
    }
}

/**
 Codable keys for Supabase integration.
 */
extension Roaster {
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case location
        case websiteUrl = "website_url"
        case instagramHandle = "instagram_handle"
        case description
        case logoUrl = "logo_url"
        case isVerified = "is_verified"
        case createdAt = "created_at"
    }
}

/**
 Sample data for previews and testing.
 */
extension Roaster {
    static let sample = Roaster(
        name: "Blue Bottle Coffee",
        location: "Oakland, CA",
        websiteUrl: "https://bluebottlecoffee.com",
        instagramHandle: "bluebottle",
        description: "Specialty coffee roaster committed to sourcing exceptional beans and roasting to perfection.",
        isVerified: true
    )

    static let samples = [
        Roaster(
            name: "Blue Bottle Coffee",
            location: "Oakland, CA",
            websiteUrl: "https://bluebottlecoffee.com",
            instagramHandle: "bluebottle",
            description: "Specialty coffee roaster",
            isVerified: true
        ),
        Roaster(
            name: "Stumptown Coffee Roasters",
            location: "Portland, OR",
            websiteUrl: "https://stumptowncoffee.com",
            instagramHandle: "stumptowncoffee",
            description: "Direct trade coffee roaster",
            isVerified: true
        ),
        Roaster(
            name: "Intelligentsia Coffee",
            location: "Chicago, IL",
            websiteUrl: "https://intelligentsiacoffee.com",
            instagramHandle: "intelligentsiacoffee",
            description: "Pioneer in specialty coffee",
            isVerified: true
        ),
        Roaster(
            name: "Counter Culture Coffee",
            location: "Durham, NC",
            websiteUrl: "https://counterculturecoffee.com",
            instagramHandle: "counterculturecoffee",
            description: "Sustainable coffee roaster",
            isVerified: true
        )
    ]
}
