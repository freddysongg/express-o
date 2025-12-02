import Foundation
import Supabase

/**
 Singleton client for Supabase database interactions.

 This class provides a centralized interface for all Supabase operations
 including authentication, database queries, storage, and real-time subscriptions.

 # Usage Example

 ```swift
 let client = DatabaseClient.shared

 Task {
     do {
         let brews: [Brew] = try await client.database
             .from("brews")
             .select()
             .eq("user_id", value: userId)
             .order("created_at", ascending: false)
             .execute()
             .value

         print("Fetched \(brews.count) brews")
     } catch {
         print("Error fetching brews: \(error)")
     }
 }
 ```

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
final class DatabaseClient: @unchecked Sendable {

    /**
     Shared singleton instance.
     */
    static let shared = DatabaseClient()

    /**
     Main Supabase client instance.

     Provides access to:
     - `auth`: Authentication methods
     - `database`: PostgreSQL queries via PostgREST
     - `storage`: File upload/download
     - `realtime`: Live database subscriptions
     - `functions`: Edge functions
     */
    let client: Supabase.SupabaseClient

    /**
     Indicates whether Supabase is properly configured.
     */
    var isConfigured: Bool {
        SupabaseConfig.isConfigured
    }

    /**
     Private initializer to enforce singleton pattern.

     Initializes the Supabase client with configuration from SupabaseConfig.
     Falls back to demo mode if credentials are not properly configured.
     */
    private init() {
        guard SupabaseConfig.isConfigured else {
            #if DEBUG
            print("⚠️ Supabase not configured - using placeholder client")
            print("📝 See SupabaseConfig.swift for setup instructions")
            #endif

            self.client = Supabase.SupabaseClient(
                supabaseURL: URL(string: "https://placeholder.supabase.co")!,
                supabaseKey: "placeholder-key"
            )
            return
        }

        guard let url = URL(string: SupabaseConfig.url) else {
            fatalError("Invalid Supabase URL: \(SupabaseConfig.url)")
        }

        self.client = Supabase.SupabaseClient(
            supabaseURL: url,
            supabaseKey: SupabaseConfig.anonKey
        )

        #if DEBUG
        print("✅ Supabase client initialized successfully")
        print("🔗 Connected to: \(url.absoluteString)")
        #endif
    }
}

/**
 Extension providing authentication helper methods.
 */
extension DatabaseClient {

    /**
     Sign in with email and password.

     - Parameters:
       - email: User email address
       - password: User password
     - Returns: Session object if successful
     - Throws: Authentication error
     */
    func signIn(email: String, password: String) async throws -> Session {
        try await client.auth.signIn(email: email, password: password)
    }

    /**
     Sign up a new user with email and password.

     - Parameters:
       - email: User email address
       - password: User password
     - Returns: Session object if successful
     - Throws: Authentication error
     */
    func signUp(email: String, password: String) async throws -> Session? {
        let response = try await client.auth.signUp(email: email, password: password)
        return response.session
    }

    /**
     Sign out the current user.

     - Throws: Sign out error
     */
    func signOut() async throws {
        try await client.auth.signOut()
    }

    /**
     Get the current authenticated user session.

     - Returns: Current session if user is authenticated, nil otherwise
     */
    func currentSession() async throws -> Session {
        try await client.auth.session
    }

    /**
     Get the current authenticated user.

     - Returns: Current user if authenticated, nil otherwise
     */
    func currentUser() async throws -> User? {
        try await client.auth.user()
    }
}

/**
 Extension providing storage helper methods.
 */
extension DatabaseClient {

    /**
     Upload an image to Supabase storage.

     - Parameters:
       - imageData: Image data to upload (JPEG, PNG, or HEIC)
       - bucket: Target storage bucket name
       - path: Storage path within bucket (e.g., "user_id/photo_id.jpg")
     - Returns: Public URL of uploaded image
     - Throws: Upload error or invalid file type
     */
    func uploadImage(
        _ imageData: Data,
        toBucket bucket: String,
        path: String
    ) async throws -> String {
        guard imageData.count <= SupabaseConfig.maxUploadSize else {
            throw SupabaseError.fileTooLarge
        }

        let mimeType = imageData.mimeType
        guard SupabaseConfig.allowedImageTypes.contains(mimeType) else {
            throw SupabaseError.invalidFileType
        }

        try await client.storage
            .from(bucket)
            .upload(
                path,
                data: imageData,
                options: FileOptions(contentType: mimeType)
            )

        let publicURL = try client.storage
            .from(bucket)
            .getPublicURL(path: path)

        return publicURL.absoluteString
    }

    /**
     Delete an image from Supabase storage.

     - Parameters:
       - path: Storage path to delete
       - bucket: Source storage bucket name
     - Throws: Deletion error
     */
    func deleteImage(atPath path: String, fromBucket bucket: String) async throws {
        try await client.storage
            .from(bucket)
            .remove(paths: [path])
    }

    /**
     Download an image from Supabase storage.

     - Parameters:
       - path: Storage path to download
       - bucket: Source storage bucket name
     - Returns: Image data
     - Throws: Download error
     */
    func downloadImage(atPath path: String, fromBucket bucket: String) async throws -> Data {
        try await client.storage
            .from(bucket)
            .download(path: path)
    }
}

/**
 Supabase-specific errors.
 */
enum SupabaseError: LocalizedError {
    case fileTooLarge
    case invalidFileType
    case notAuthenticated
    case uploadFailed(String)

    var errorDescription: String? {
        switch self {
        case .fileTooLarge:
            return "File size exceeds maximum allowed size of \(SupabaseConfig.maxUploadSize / 1024 / 1024)MB"
        case .invalidFileType:
            return "File type not allowed. Supported types: JPEG, PNG, HEIC"
        case .notAuthenticated:
            return "User must be authenticated to perform this action"
        case .uploadFailed(let message):
            return "Upload failed: \(message)"
        }
    }
}

/**
 Extension to detect MIME type from image data.
 */
private extension Data {
    var mimeType: String {
        var values = [UInt8](repeating: 0, count: 1)
        copyBytes(to: &values, count: 1)

        switch values[0] {
        case 0xFF:
            return "image/jpeg"
        case 0x89:
            return "image/png"
        case 0x00:
            return "image/heic"
        default:
            return "application/octet-stream"
        }
    }
}
