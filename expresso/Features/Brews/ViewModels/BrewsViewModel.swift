import Foundation
import SwiftUI
import Supabase

/**
 ViewModel for managing brew-related operations.

 Handles fetching, creating, updating, and deleting brews
 from Supabase database. Publishes state updates to SwiftUI views.

 # Usage Example

 ```swift
 @StateObject private var viewModel = BrewsViewModel()

 var body: some View {
     List(viewModel.brews) { brew in
         Text(brew.method)
     }
     .task {
         await viewModel.fetchBrews()
     }
 }
 ```

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
@MainActor
@Observable
final class BrewsViewModel {

    /**
     Current list of brews.
     */
    private(set) var brews: [Brew] = []

    /**
     Loading state.
     */
    private(set) var isLoading = false

    /**
     Error state.
     */
    private(set) var error: Error?

    /**
     Supabase client reference.
     */
    private let supabase = DatabaseClient.shared

    /**
     Fetches all brews for the current user.

     - Throws: Database or network errors
     */
    func fetchBrews() async {
        isLoading = true
        error = nil

        do {
            guard let userId = try await supabase.currentUser()?.id else {
                throw BrewsError.notAuthenticated
            }

            let response: [Brew] = try await supabase.client
                .from("brews")
                .select()
                .eq("user_id", value: userId.uuidString)
                .order("created_at", ascending: false)
                .execute()
                .value

            brews = response
            isLoading = false
            
        } catch {
            isLoading = false
            
            // Suppress session missing error as it's expected for unauthenticated users
            let errorString = String(describing: error)
            if errorString.contains("sessionMissing") || errorString.contains("notAuthenticated") {
                // Load sample data for unauthenticated/demo users
                self.brews = Brew.samples
                #if DEBUG
                print("⚠️ Unauthenticated - Loaded sample brews")
                #endif
            } else {
                self.error = error
                #if DEBUG
                print("❌ Error fetching brews: \(error)")
                #endif
            }
        }
    }

    /**
     Creates a new brew.

     - Parameter brew: Brew to create
     - Throws: Database or network errors
     */
    func createBrew(_ brew: Brew) async throws {
        isLoading = true
        error = nil

        do {
            let created: Brew = try await supabase.client
                .from("brews")
                .insert(brew)
                .select()
                .single()
                .execute()
                .value

            brews.insert(created, at: 0)
            isLoading = false

        } catch {
            self.error = error
            isLoading = false
            throw error
        }
    }

    /**
     Updates an existing brew.

     - Parameter brew: Brew with updated values
     - Throws: Database or network errors
     */
    func updateBrew(_ brew: Brew) async throws {
        isLoading = true
        error = nil

        do {
            let updated: Brew = try await supabase.client
                .from("brews")
                .update(brew)
                .eq("id", value: brew.id.uuidString)
                .select()
                .single()
                .execute()
                .value

            if let index = brews.firstIndex(where: { $0.id == brew.id }) {
                brews[index] = updated
            }

            isLoading = false

        } catch {
            self.error = error
            isLoading = false
            throw error
        }
    }

    /**
     Deletes a brew.

     - Parameter brew: Brew to delete
     - Throws: Database or network errors
     */
    func deleteBrew(_ brew: Brew) async throws {
        isLoading = true
        error = nil

        do {
            try await supabase.client
                .from("brews")
                .delete()
                .eq("id", value: brew.id.uuidString)
                .execute()

            brews.removeAll { $0.id == brew.id }
            isLoading = false

        } catch {
            self.error = error
            isLoading = false
            throw error
        }
    }

    /**
     Uploads a brew photo to Supabase storage.

     - Parameters:
       - imageData: Image data to upload
       - brewId: Brew identifier
     - Returns: Public URL of uploaded image
     - Throws: Upload or network errors
     */
    func uploadBrewPhoto(_ imageData: Data, brewId: UUID) async throws -> String {
        let path = "\(brewId.uuidString)/photo.jpg"

        return try await supabase.uploadImage(
            imageData,
            toBucket: SupabaseConfig.brewPhotosBucket,
            path: path
        )
    }
}

/**
 Brews-specific errors.
 */
enum BrewsError: LocalizedError {
    case notAuthenticated
    case brewNotFound
    case invalidData

    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "User must be authenticated to manage brews"
        case .brewNotFound:
            return "Brew not found"
        case .invalidData:
            return "Invalid brew data provided"
        }
    }
}
