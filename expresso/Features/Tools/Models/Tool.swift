import Foundation

/**
 Tool model representing brewing equipment.

 Captures information about coffee brewing tools and equipment
 including grinders, machines, filters, and accessories.

 # Database Schema

 Corresponds to the `tools` table in Supabase:
 - Primary key: `id` (UUID)
 - Foreign keys: `user_id`
 - Indexed on: `user_id`, `type`

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
struct Tool: Identifiable, Codable, Sendable {

    /**
     Tool type enumeration.
     */
    enum ToolType: String, Codable, CaseIterable, Sendable {
        case grinder = "Grinder"
        case espressoMachine = "Espresso Machine"
        case pourOver = "Pour Over"
        case aeropress = "Aeropress"
        case frenchPress = "French Press"
        case mokapot = "Moka Pot"
        case siphon = "Siphon"
        case coldBrewer = "Cold Brewer"
        case scale = "Scale"
        case kettle = "Kettle"
        case thermometer = "Thermometer"
        case filter = "Filter"
        case tamper = "Tamper"
        case other = "Other"

        var icon: String {
            switch self {
            case .grinder: return "circle.grid.cross.fill"
            case .espressoMachine: return "powerplug.fill"
            case .pourOver: return "drop.fill"
            case .aeropress: return "cylinder.fill"
            case .frenchPress: return "cup.and.saucer.fill"
            case .mokapot: return "flame.fill"
            case .siphon: return "flask.fill"
            case .coldBrewer: return "snowflake"
            case .scale: return "scalemass.fill"
            case .kettle: return "bonjour"
            case .thermometer: return "thermometer"
            case .filter: return "square.grid.3x3.fill"
            case .tamper: return "hammer.fill"
            case .other: return "wrench.and.screwdriver.fill"
            }
        }
    }

    /**
     Unique identifier for the tool.
     */
    let id: UUID

    /**
     User who owns this tool.
     */
    let userId: UUID

    /**
     Tool type category.
     */
    let type: ToolType

    /**
     Brand or manufacturer name.
     */
    let brand: String?

    /**
     Model name or number.
     */
    let model: String?

    /**
     Purchase date.
     */
    let purchaseDate: Date?

    /**
     Additional notes about the tool.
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
     Computed display name.
     */
    var displayName: String {
        if let brand, let model {
            return "\(brand) \(model)"
        } else if let brand {
            return brand
        } else if let model {
            return model
        } else {
            return type.rawValue
        }
    }

    /**
     Initializes a new tool.

     - Parameters:
       - id: Unique identifier (default: new UUID)
       - userId: User who owns the tool
       - type: Tool type category
       - brand: Brand name
       - model: Model name
       - purchaseDate: Purchase date
       - notes: Additional notes
       - photoUrl: Photo URL
       - createdAt: Creation date (default: now)
     */
    init(
        id: UUID = UUID(),
        userId: UUID,
        type: ToolType,
        brand: String? = nil,
        model: String? = nil,
        purchaseDate: Date? = nil,
        notes: String? = nil,
        photoUrl: String? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.type = type
        self.brand = brand
        self.model = model
        self.purchaseDate = purchaseDate
        self.notes = notes
        self.photoUrl = photoUrl
        self.createdAt = createdAt
    }
}

/**
 Codable keys for Supabase integration.
 */
extension Tool {
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case type
        case brand
        case model
        case purchaseDate = "purchase_date"
        case notes
        case photoUrl = "photo_url"
        case createdAt = "created_at"
    }
}

/**
 Custom coding for ToolType enum.
 */
extension Tool.ToolType {
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(String.self)
        self = Tool.ToolType(rawValue: rawValue) ?? .other
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(self.rawValue)
    }
}

/**
 Sample data for previews and testing.
 */
extension Tool {
    static let sample = Tool(
        userId: UUID(),
        type: .grinder,
        brand: "Baratza",
        model: "Encore",
        purchaseDate: Calendar.current.date(byAdding: .year, value: -1, to: Date()),
        notes: "Great all-purpose grinder for pour over and drip coffee"
    )

    static let samples = [
        Tool(
            userId: UUID(),
            type: .grinder,
            brand: "Baratza",
            model: "Encore",
            notes: "Reliable burr grinder"
        ),
        Tool(
            userId: UUID(),
            type: .espressoMachine,
            brand: "Breville",
            model: "Bambino Plus",
            notes: "Compact espresso machine"
        ),
        Tool(
            userId: UUID(),
            type: .pourOver,
            brand: "Hario",
            model: "V60 Size 02",
            notes: "Ceramic dripper"
        ),
        Tool(
            userId: UUID(),
            type: .scale,
            brand: "Acaia",
            model: "Pearl",
            notes: "Bluetooth-enabled precision scale"
        ),
        Tool(
            userId: UUID(),
            type: .kettle,
            brand: "Fellow",
            model: "Stagg EKG",
            notes: "Electric gooseneck kettle"
        )
    ]
}
