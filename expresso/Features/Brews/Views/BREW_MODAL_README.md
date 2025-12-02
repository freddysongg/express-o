# Add/Edit Brew Modal - Component Documentation

## Overview

The `AddEditBrewModal` is a comprehensive brew logging interface that matches the reference design with premium glass morphism styling. It provides a two-section flow for capturing all brew details with smooth animations and intuitive controls.

## Component Structure

### Main Components

#### 1. AddEditBrewModal
The main modal view with two sections accessible via TabView pagination.

**Features:**
- Large presentation detent for full-screen experience
- Two-page flow with page indicators
- Save/Cancel navigation controls
- Glass morphism throughout

**Sections:**
1. Beverage & Rating (Section 0)
2. Equipment & Parameters (Section 1)

#### 2. GlassStarRating
Interactive 5-star rating component with glass styling.

**Usage:**
```swift
GlassStarRating(rating: $overallRating)
```

**Features:**
- Tap to select rating (1-5 stars)
- Filled stars use `.espresso` color
- Smooth spring animations
- Touch-optimized spacing

#### 3. GlassSlider
Custom slider with brown gradient fill and glass track.

**Usage:**
```swift
GlassSlider(
    value: $acidityLevel,
    range: 0...10,
    step: 1
)
```

**Features:**
- Glass track with subtle border
- Espresso gradient fill
- Smooth value updates
- Works with any range

#### 4. GlassSliderRow
Slider with title and value display.

**Usage:**
```swift
GlassSliderRow(
    title: "Acidity",
    value: $acidityLevel,
    range: 0...10,
    step: 1
)
```

**Features:**
- Title label on left
- Value display on right (e.g., "7/10")
- Integrated GlassSlider
- Consistent spacing

#### 5. GlassAdjustableSlider
Advanced slider with +/- buttons for precise control.

**Usage:**
```swift
GlassAdjustableSlider(
    title: "Grind",
    value: $grindSize,
    range: 0...10,
    step: 0.5,
    format: "%.1f"
)
```

**Features:**
- Increment/decrement buttons
- Custom value formatting
- Slider for quick adjustments
- Respects min/max bounds

#### 6. BrewParameter
Display-only parameter card for brewing values.

**Usage:**
```swift
BrewParameter(
    title: "Temperature",
    value: "93°C"
)
```

**Features:**
- Glass background
- Centered layout
- Title above value
- Flexible width

## Section Details

### Section 1: Beverage & Rating

**Components:**
1. **Date & Coffee Header**: Shows selected date and coffee bean
2. **Beverage Type Selector**: Horizontal scrolling pill buttons
3. **Milk Type Dropdown**: Glass-styled menu picker
4. **Rating Section**: Star rating + 3 sliders (Acidity, Body, Sweetness)
5. **Taste Notes**: Multi-line text field with glass styling

**State Variables:**
- `selectedBeverage`: String (default: "Espresso")
- `selectedMilkType`: String (default: "Dairy")
- `overallRating`: Int (default: 4)
- `acidityLevel`: Double (0-10, default: 7.0)
- `bodyLevel`: Double (0-10, default: 8.0)
- `sweetnessLevel`: Double (0-10, default: 6.0)
- `tasteNotes`: String

### Section 2: Equipment & Parameters

**Components:**
1. **Equipment Settings**: 3 adjustable sliders with +/- controls
   - Grind (0-10, step 0.5)
   - Dose Weight (10-25g, step 0.5)
   - RPM (100-500, step 10)

2. **Brewing Parameters**: 6 read-only parameter cards in 2-column grid
   - Temperature (°C)
   - Pre-infusion (seconds)
   - Pressure (bar)
   - Brew Time (seconds)
   - Output (grams)
   - Ratio (calculated from dose/output)

**State Variables:**
- `grindSize`: Double (default: 5.0)
- `doseWeight`: Double (default: 18.0)
- `rpm`: Double (default: 300)
- `temperature`: Double (default: 93)
- `preInfusion`: Double (default: 8)
- `pressure`: Double (default: 9)
- `brewTime`: Double (default: 28)
- `output`: Double (default: 40)

## Design System Integration

### Glass Components Used
- `GlassCard`: All container sections
- `GlassPillButton`: Beverage type selector
- `GlassCircleButton`: Increment/decrement controls
- `.glassBackground()`: Parameter cards and controls

### Colors
- `.espresso`: Filled stars, slider fills, highlights
- `.coffeeBrown`: Background gradient
- `.primary`: Main text
- `.secondary`: Labels and metadata

### Animations
- `Animation.glassSpring`: Custom spring animation
  - Response: 0.3
  - Damping: 0.7
  - Used for all value changes

### Typography
- `.headline`: Section titles, parameter values
- `.subheadline`: Slider labels, milk type
- `.caption`: Parameter titles
- `.title3`: Star icons

## Usage Examples

### Basic Add Modal
```swift
.sheet(isPresented: $showingNewBrew) {
    AddEditBrewModal(isEditMode: false)
}
```

### Edit Existing Brew
```swift
.sheet(isPresented: $showingEditBrew) {
    AddEditBrewModal(isEditMode: true)
}
```

### Custom Navigation
```swift
NavigationLink {
    AddEditBrewModal(isEditMode: false)
} label: {
    Text("New Brew")
}
```

## Customization

### Adding Beverage Types
Update the `beverageTypes` array:
```swift
let beverageTypes = [
    ("Espresso", "☕"),
    ("Your Custom Type", "🍵"),
    // ... more types
]
```

### Adding Milk Types
Update the `milkTypes` array:
```swift
let milkTypes = ["None", "Dairy", "Oat", "Custom"]
```

### Changing Value Ranges
Modify the range parameters:
```swift
GlassAdjustableSlider(
    title: "Grind",
    value: $grindSize,
    range: 0...15,  // Custom range
    step: 0.25,     // Finer steps
    format: "%.2f"  // More precision
)
```

## Accessibility

All components include:
- Semantic labels
- VoiceOver support via native SwiftUI controls
- Touch-optimized spacing (44pt minimum)
- High contrast mode support
- Dynamic Type compatibility

## Performance Notes

- Uses `@State` for lightweight local state
- `TabView` lazy loads sections
- Animations use `.glassSpring` for smooth 60fps
- Glass effects use native `.ultraThinMaterial` for optimal performance

## Future Enhancements

Potential additions:
1. Photo attachment for brew shots
2. Timer integration for brew time
3. Bean selection picker
4. Equipment presets
5. History comparison
6. Share to social media
7. Export brew recipe
8. Voice notes recording

## File Structure

```
Features/Brews/Views/
├── AddEditBrewModal.swift          # Main modal + all components
├── BrewDetailView.swift            # Detail view for existing brews
└── BREW_MODAL_README.md           # This file
```

## Related Components

- `GlassCard` - `/Core/Design/GlassComponents/GlassCard.swift`
- `GlassButton` - `/Core/Design/GlassComponents/GlassButton.swift`
- `GlassPillButton` - `/Core/Design/GlassComponents/GlassButton.swift`
- `GlassCircleButton` - `/Core/Design/GlassComponents/GlassButton.swift`
- Color Theme - `/Core/Extensions/Color+Theme.swift`
- Glass Modifiers - `/Core/Extensions/View+Glass.swift`

## Testing

Preview configurations included:
- Add mode (dark theme)
- Edit mode (dark theme)
- Light mode support

Run previews:
```swift
#Preview("Add Brew Mode") {
    AddEditBrewModal(isEditMode: false)
        .preferredColorScheme(.dark)
}
```

## Author
express-o Team - Version 1.0 - iOS 18.0+
