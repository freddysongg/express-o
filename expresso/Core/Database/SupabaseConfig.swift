import Foundation

/**
 Configuration for Supabase client connection.

 # Setup Instructions

 1. Create a Supabase project at https://supabase.com
 2. Navigate to Project Settings → API
 3. Copy your project URL and anon/public key
 4. Add to Xcode:
    - Create a `Config.xcconfig` file (not tracked in git)
    - Add: `SUPABASE_URL = your_project_url`
    - Add: `SUPABASE_ANON_KEY = your_anon_key`
 5. Update Info.plist to reference these values
 6. Alternatively, use environment variables or a secure secrets manager

 # Environment Variables (Recommended for Development)

 Add to your Xcode scheme:
 - `SUPABASE_URL`: Your project URL
 - `SUPABASE_ANON_KEY`: Your anonymous key

 # Security Notes

 - NEVER commit actual credentials to version control
 - Use environment-specific configurations
 - The anon key is safe for client-side use (read-only access with RLS)
 - Implement Row Level Security (RLS) policies in Supabase
 - For production, consider using a secrets management service

 - Author: express-o Team
 - Version: 1.0
 */
enum SupabaseConfig {

    /**
     Supabase project URL.

     Format: https://your-project-id.supabase.co

     This value should be loaded from:
     1. Environment variable (preferred)
     2. Build configuration file
     3. Secure storage (production)
     */
    static var url: String {
        if let envURL = ProcessInfo.processInfo.environment["SUPABASE_URL"], !envURL.isEmpty {
            return envURL
        }

        if let plistURL = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String, !plistURL.isEmpty {
            return plistURL
        }

        #if DEBUG
        return "https://your-project-id.supabase.co"
        #else
        fatalError("SUPABASE_URL not configured. Please add to environment variables or Info.plist")
        #endif
    }

    /**
     Supabase anonymous/public API key.

     This key is safe for client-side use when combined with
     Row Level Security (RLS) policies in your Supabase database.

     The anon key grants read-only access by default.
     Write access requires authentication and proper RLS policies.

     This value should be loaded from:
     1. Environment variable (preferred)
     2. Build configuration file
     3. Secure storage (production)
     */
    static var anonKey: String {
        if let envKey = ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"], !envKey.isEmpty {
            return envKey
        }

        if let plistKey = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String, !plistKey.isEmpty {
            return plistKey
        }

        #if DEBUG
        return "your-anon-key-here"
        #else
        fatalError("SUPABASE_ANON_KEY not configured. Please add to environment variables or Info.plist")
        #endif
    }

    /**
     Validates that configuration values are properly set.

     Returns: `true` if configuration appears valid, `false` otherwise
     */
    static var isConfigured: Bool {
        return !url.contains("your-project-id") && !anonKey.contains("your-anon-key")
    }

    /**
     Storage bucket name for brew photos.
     */
    static let brewPhotosBucket = "brew-photos"

    /**
     Storage bucket name for bean photos.
     */
    static let beanPhotosBucket = "bean-photos"

    /**
     Storage bucket name for user profile photos.
     */
    static let profilePhotosBucket = "profile-photos"

    /**
     Maximum file upload size in bytes (5 MB).
     */
    static let maxUploadSize: Int = 5 * 1024 * 1024

    /**
     Allowed image MIME types for uploads.
     */
    static let allowedImageTypes = ["image/jpeg", "image/png", "image/heic"]
}

/**
 # Suggested Supabase Database Schema

 ## Table: brews

 ```sql
 CREATE TABLE brews (
   id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
   user_id UUID REFERENCES auth.users NOT NULL,
   bean_id UUID REFERENCES beans,
   tool_id UUID REFERENCES tools,
   method VARCHAR(50) NOT NULL,
   grind_size VARCHAR(50),
   dose_grams DECIMAL(5,2),
   water_ml DECIMAL(6,2),
   temperature_celsius DECIMAL(4,1),
   extraction_time_seconds INTEGER,
   yield_grams DECIMAL(5,2),
   rating INTEGER CHECK (rating >= 1 AND rating <= 5),
   notes TEXT,
   photo_url TEXT,
   created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
   updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
 );

 CREATE INDEX idx_brews_user_id ON brews(user_id);
 CREATE INDEX idx_brews_bean_id ON brews(bean_id);
 CREATE INDEX idx_brews_created_at ON brews(created_at DESC);
 ```

 ## Table: beans

 ```sql
 CREATE TABLE beans (
   id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
   user_id UUID REFERENCES auth.users NOT NULL,
   roaster_id UUID REFERENCES roasters,
   name VARCHAR(200) NOT NULL,
   origin VARCHAR(100),
   roast_level VARCHAR(50),
   roast_date DATE,
   flavor_notes TEXT[],
   process_method VARCHAR(100),
   elevation_meters INTEGER,
   photo_url TEXT,
   purchase_date DATE,
   price_paid DECIMAL(10,2),
   weight_grams DECIMAL(6,2),
   is_favorite BOOLEAN DEFAULT false,
   created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
   updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
 );

 CREATE INDEX idx_beans_user_id ON beans(user_id);
 CREATE INDEX idx_beans_roaster_id ON beans(roaster_id);
 ```

 ## Table: roasters

 ```sql
 CREATE TABLE roasters (
   id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
   name VARCHAR(200) NOT NULL,
   location VARCHAR(200),
   website_url TEXT,
   instagram_handle VARCHAR(100),
   description TEXT,
   logo_url TEXT,
   is_verified BOOLEAN DEFAULT false,
   created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
 );

 CREATE INDEX idx_roasters_name ON roasters(name);
 ```

 ## Table: tools

 ```sql
 CREATE TABLE tools (
   id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
   user_id UUID REFERENCES auth.users NOT NULL,
   type VARCHAR(50) NOT NULL,
   brand VARCHAR(100),
   model VARCHAR(100),
   purchase_date DATE,
   notes TEXT,
   photo_url TEXT,
   created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
 );

 CREATE INDEX idx_tools_user_id ON tools(user_id);
 CREATE INDEX idx_tools_type ON tools(type);
 ```

 ## Row Level Security (RLS) Policies

 ```sql
 ALTER TABLE brews ENABLE ROW LEVEL SECURITY;
 ALTER TABLE beans ENABLE ROW LEVEL SECURITY;
 ALTER TABLE tools ENABLE ROW LEVEL SECURITY;

 CREATE POLICY "Users can view own brews"
   ON brews FOR SELECT
   USING (auth.uid() = user_id);

 CREATE POLICY "Users can insert own brews"
   ON brews FOR INSERT
   WITH CHECK (auth.uid() = user_id);

 CREATE POLICY "Users can update own brews"
   ON brews FOR UPDATE
   USING (auth.uid() = user_id);

 CREATE POLICY "Users can delete own brews"
   ON brews FOR DELETE
   USING (auth.uid() = user_id);
 ```

 Apply similar policies for beans and tools tables.
 */
