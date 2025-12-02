import Foundation

/**
 Brew model representing a single coffee brewing session.

 This model captures all relevant information about a brew including
 the coffee beans used, brewing method, parameters, and tasting notes.

 # Database Schema

 Corresponds to the `brews` table in Supabase:
 - Primary key: `id` (UUID)
 - Foreign keys: `bean_id`, `tool_id`, `user_id`
 - Indexed on: `user_id`, `bean_id`, `created_at`

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct Brew: Identifiable, Codable, Sendable {

    /**
     Unique identifier for the brew.
     */
    let id: UUID

    /**
     User who created this brew.
     */
    let userId: UUID

    /**
     Coffee bean used for this brew.
     */
    let beanId: UUID?

    /**
     Brewing tool used.
     */
    let toolId: UUID?

    /**
     Brewing method (e.g., "V60", "Espresso", "Aeropress").
     */
    let method: String

    /**
     Grind size description (e.g., "Medium-fine", "Coarse").
     */
    let grindSize: String?

    /**
     Coffee dose in grams.
     */
    let doseGrams: Double?

    /**
     Water volume in milliliters.
     */
    let waterMl: Double?

    /**
     Water temperature in Celsius.
     */
    let temperatureCelsius: Double?

    /**
     Total extraction time in seconds.
     */
    let extractionTimeSeconds: Int?

    /**
     Final brew yield in grams.
     */
    let yieldGrams: Double?

    /**
     User rating (1-5 stars).
     */
    let rating: Int?

    /**
     Tasting notes and observations.
     */
    let notes: String?

    /**
     Photo URL from Supabase storage.
     */
    let photoUrl: String?

    /**
     Creation timestamp.
     */
    let createdAt: Date

    /**
     Last update timestamp.
     */
    let updatedAt: Date

    /**
     Computed brew ratio (water:coffee).

     Returns nil if dose or water values are missing.
     */
    var brewRatio: Double? {
        guard let dose = doseGrams,
              let water = waterMl,
              dose > 0 else {
            return nil
        }
        return water / dose
    }

    /**
     Formatted extraction time (e.g., "2:30").

     Returns nil if extraction time is not set.
     */
    var formattedExtractionTime: String? {
        guard let seconds = extractionTimeSeconds else {
            return nil
        }

        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%d:%02d", minutes, remainingSeconds)
    }

    /**
     Initializes a new brew.

     - Parameters:
       - id: Unique identifier (default: new UUID)
       - userId: User who created the brew
       - beanId: Coffee bean used
       - toolId: Brewing tool used
       - method: Brewing method
       - grindSize: Grind size description
       - doseGrams: Coffee dose in grams
       - waterMl: Water volume in milliliters
       - temperatureCelsius: Water temperature
       - extractionTimeSeconds: Extraction duration
       - yieldGrams: Final brew yield
       - rating: User rating (1-5)
       - notes: Tasting notes
       - photoUrl: Photo URL
       - createdAt: Creation date (default: now)
       - updatedAt: Update date (default: now)
     */
    init(
        id: UUID = UUID(),
        userId: UUID,
        beanId: UUID? = nil,
        toolId: UUID? = nil,
        method: String,
        grindSize: String? = nil,
        doseGrams: Double? = nil,
        waterMl: Double? = nil,
        temperatureCelsius: Double? = nil,
        extractionTimeSeconds: Int? = nil,
        yieldGrams: Double? = nil,
        rating: Int? = nil,
        notes: String? = nil,
        photoUrl: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.beanId = beanId
        self.toolId = toolId
        self.method = method
        self.grindSize = grindSize
        self.doseGrams = doseGrams
        self.waterMl = waterMl
        self.temperatureCelsius = temperatureCelsius
        self.extractionTimeSeconds = extractionTimeSeconds
        self.yieldGrams = yieldGrams
        self.rating = rating
        self.notes = notes
        self.photoUrl = photoUrl
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

/**
 Codable keys for Supabase integration.

 Maps Swift property names to database column names.
 */
extension Brew {
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case beanId = "bean_id"
        case toolId = "tool_id"
        case method
        case grindSize = "grind_size"
        case doseGrams = "dose_grams"
        case waterMl = "water_ml"
        case temperatureCelsius = "temperature_celsius"
        case extractionTimeSeconds = "extraction_time_seconds"
        case yieldGrams = "yield_grams"
        case rating
        case notes
        case photoUrl = "photo_url"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

/**
 Sample data for previews and testing.
 */
extension Brew {
    static let sample = Brew(
        userId: UUID(),
        beanId: UUID(),
        toolId: UUID(),
        method: "V60",
        grindSize: "Medium-fine",
        doseGrams: 18.0,
        waterMl: 300.0,
        temperatureCelsius: 93.0,
        extractionTimeSeconds: 180,
        yieldGrams: 280.0,
        rating: 5,
        notes: "Bright acidity with floral notes. Perfect extraction."
    )

    static let samples = [
        Brew(
            userId: UUID(),
            method: "Espresso",
            doseGrams: 18.0,
            waterMl: 36.0,
            temperatureCelsius: 94.0,
            extractionTimeSeconds: 28,
            yieldGrams: 36.0,
            rating: 5,
            notes: "Rich crema, balanced sweetness"
        ),
        Brew(
            userId: UUID(),
            method: "Aeropress",
            doseGrams: 15.0,
            waterMl: 220.0,
            temperatureCelsius: 85.0,
            extractionTimeSeconds: 150,
            rating: 4,
            notes: "Clean cup, slight bitterness"
        ),
        Brew(
            userId: UUID(),
            method: "French Press",
            doseGrams: 30.0,
            waterMl: 500.0,
            temperatureCelsius: 96.0,
            extractionTimeSeconds: 240,
            rating: 4,
            notes: "Full body, chocolatey"
        )
    ]
}
