# Cloth Billing System

A production-ready Flutter application for managing cloth inventory and sales with exact integer mathematics.

## Features

- **Home Dashboard**: Central navigation with "Purchased" and "Sold" sections
- **Sold Section**: Complete billing calculator with exact weight and price calculations
- **Material Design 3**: Modern UI with custom color palette
- **Exact Math**: Integer-based calculations to avoid floating-point errors
- **Responsive Design**: Works across different screen sizes

## Color Palette

The app uses a beautiful color scheme from [ColorHunt](https://colorhunt.co/palette/7adaa5239ba7ececbbe1aa36):

- **Light Green** (#7ADAA5): Primary accent, buttons
- **Teal Blue** (#239BA7): Headers, navigation, primary text
- **Light Cream** (#ECECBB): Background color
- **Gold Yellow** (#E1AA36): Secondary accent, highlights

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── views/
│   └── home_page.dart          # Main dashboard with navigation cards
└── sold/                       # Sold items module
    ├── models/
    │   └── bundle.dart         # Bundle data model with integer math
    ├── controllers/
    │   └── calculator_controller.dart  # GetX controller for state management
    └── views/
        └── weight_calculator_page.dart # Billing calculator UI
```

## Technical Implementation

### Exact Integer Mathematics

- Weight stored as **grams (int)** instead of kg (double)
- Price stored as **paisa (int)** instead of rupees (double)
- Calculation: `(totalGrams × paisaPerKg) ÷ 1000` with HALF-UP rounding
- No floating-point precision issues

### Input Validation

- **Weight**: Regex `^\d+(\.\d{1,3})?$` (max 3 decimal places)
- **Price**: Regex `^\d+(\.\d{1,2})?$` (max 2 decimal places)

### Manual Test Verification

**Test Case**: 45.700 kg + 50.000 kg = 95.700 kg at ₹150/kg

**Expected Result**: ₹14,355.00

**Calculation**:

- Total weight: 95.700 kg = 95,700 grams
- Price per kg: ₹150 = 15,000 paisa per kg
- Total price: (95,700 × 15,000) ÷ 1000 = 1,435,500 paisa = ₹14,355.00

## Dependencies

- `flutter` - Flutter SDK
- `get: ^4.6.6` - State management and navigation
- `intl: ^0.19.0` - Internationalization and currency formatting

## Getting Started

1. **Install dependencies**:

   ```bash
   flutter pub get
   ```

2. **Run the app**:

   ```bash
   flutter run
   ```

3. **Build for production**:
   ```bash
   flutter build web
   # or
   flutter build apk
   ```

## Usage

1. **Home Page**: Select either "Purchased" (coming soon) or "Sold" to manage transactions
2. **Sold Calculator**:
   - Set price per kg
   - Add bundles by weight
   - View real-time calculations
   - Remove bundles individually or clear all
3. **Navigation**: Use the back button to return to home page

## Architecture

- **MVC Pattern**: Model-View-Controller separation
- **GetX State Management**: Reactive state updates
- **Modular Structure**: Organized by feature (sold/purchased)
- **Material Design 3**: Modern Flutter UI guidelines
