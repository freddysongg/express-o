import Foundation

/**
 Bean model representing a coffee bean variety.

 Captures information about coffee beans including origin, roast level,
 flavor profile, and purchase details.

 # Database Schema

 Corresponds to the `beans` table in Supabase:
 - Primary key: `id` (UUID)
 - Foreign keys: `roaster_id`, `user_id`
 - Indexed on: `user_id`, `roaster_id`

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct Bean: Identifiable, Codable, Sendable {

    /**
     Unique identifier for the bean.
     */
    let id: UUID

    /**
     User who added this bean to their collection.
     */
    let userId: UUID

    /**
     Roaster who produced this bean.
     */
    let roasterId: UUID?

    /**
     Bean name or blend name.
     */
    let name: String

    /**
     Country or region of origin.
     */
    let origin: String?

    /**
     Roast level (e.g., "Light", "Medium", "Dark").
     */
    let roastLevel: String?

    /**
     Date the beans were roasted.
     */
    let roastDate: Date?

    /**
     Flavor notes and tasting descriptors.
     */
    let flavorNotes: [String]

    /**
     Processing method (e.g., "Washed", "Natural", "Honey").
     */
    let processMethod: String?

    /**
     Growing elevation in meters.
     */
    let elevationMeters: Int?

    /**
     Photo URL from Supabase storage.
     */
    let photoUrl: String?

    /**
     Date the beans were purchased.
     */
    let purchaseDate: Date?

    /**
     Price paid for the beans.
     */
    let pricePaid: Double?

    /**
     Total weight in grams.
     */
    let weightGrams: Double?

    /**
     Whether this bean is marked as favorite.
     */
    let isFavorite: Bool

    /**
     Creation timestamp.
     */
    let createdAt: Date

    /**
     Last update timestamp.
     */
    let updatedAt: Date

    /**
     Days since roast date.

     Returns nil if roast date is not set.
     */
    var daysSinceRoast: Int? {
        guard let roastDate else { return nil }
        return Calendar.current.dateComponents([.day], from: roastDate, to: Date()).day
    }

    /**
     Whether beans are considered fresh (< 30 days since roast).
     */
    var isFresh: Bool {
        guard let days = daysSinceRoast else { return false }
        return days < 30
    }

    /**
     Initializes a new bean.

     - Parameters:
       - id: Unique identifier (default: new UUID)
       - userId: User who owns the bean
       - roasterId: Roaster who produced the bean
       - name: Bean name or blend
       - origin: Country or region
       - roastLevel: Roast level description
       - roastDate: When the beans were roasted
       - flavorNotes: Tasting descriptors
       - processMethod: Processing method
       - elevationMeters: Growing elevation
       - photoUrl: Photo URL
       - purchaseDate: Purchase date
       - pricePaid: Price paid
       - weightGrams: Total weight
       - isFavorite: Favorite status
       - createdAt: Creation date (default: now)
       - updatedAt: Update date (default: now)
     */
    init(
        id: UUID = UUID(),
        userId: UUID,
        roasterId: UUID? = nil,
        name: String,
        origin: String? = nil,
        roastLevel: String? = nil,
        roastDate: Date? = nil,
        flavorNotes: [String] = [],
        processMethod: String? = nil,
        elevationMeters: Int? = nil,
        photoUrl: String? = nil,
        purchaseDate: Date? = nil,
        pricePaid: Double? = nil,
        weightGrams: Double? = nil,
        isFavorite: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.roasterId = roasterId
        self.name = name
        self.origin = origin
        self.roastLevel = roastLevel
        self.roastDate = roastDate
        self.flavorNotes = flavorNotes
        self.processMethod = processMethod
        self.elevationMeters = elevationMeters
        self.photoUrl = photoUrl
        self.purchaseDate = purchaseDate
        self.pricePaid = pricePaid
        self.weightGrams = weightGrams
        self.isFavorite = isFavorite
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

/**
 Codable keys for Supabase integration.
 */
extension Bean {
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case roasterId = "roaster_id"
        case name
        case origin
        case roastLevel = "roast_level"
        case roastDate = "roast_date"
        case flavorNotes = "flavor_notes"
        case processMethod = "process_method"
        case elevationMeters = "elevation_meters"
        case photoUrl = "photo_url"
        case purchaseDate = "purchase_date"
        case pricePaid = "price_paid"
        case weightGrams = "weight_grams"
        case isFavorite = "is_favorite"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

/**
 Sample data for previews and testing.
 */
extension Bean {
    static let sample = Bean(
        userId: UUID(),
        roasterId: UUID(),
        name: "Ethiopian Yirgacheffe",
        origin: "Ethiopia",
        roastLevel: "Light",
        roastDate: Calendar.current.date(byAdding: .day, value: -7, to: Date()),
        flavorNotes: ["Floral", "Citrus", "Bergamot", "Black Tea"],
        processMethod: "Washed",
        elevationMeters: 1800,
        purchaseDate: Date(),
        pricePaid: 18.50,
        weightGrams: 340,
        isFavorite: true
    )

    static let samples = [
        Bean(
            userId: UUID(),
            name: "Ethiopian Yirgacheffe",
            origin: "Ethiopia",
            roastLevel: "Light",
            roastDate: Calendar.current.date(byAdding: .day, value: -7, to: Date()),
            flavorNotes: ["Floral", "Citrus", "Bergamot"],
            processMethod: "Washed",
            isFavorite: true
        ),
        Bean(
            userId: UUID(),
            name: "Colombian Supremo",
            origin: "Colombia",
            roastLevel: "Medium",
            roastDate: Calendar.current.date(byAdding: .day, value: -14, to: Date()),
            flavorNotes: ["Chocolate", "Caramel", "Nuts"],
            processMethod: "Washed",
            isFavorite: false
        ),
        Bean(
            userId: UUID(),
            name: "Kenyan AA",
            origin: "Kenya",
            roastLevel: "Light-Medium",
            roastDate: Calendar.current.date(byAdding: .day, value: -10, to: Date()),
            flavorNotes: ["Blackcurrant", "Winey", "Bright"],
            processMethod: "Washed",
            elevationMeters: 1700,
            isFavorite: true
        )
    ]
}
