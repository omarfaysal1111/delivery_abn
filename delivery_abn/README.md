# Delivery App

A Flutter application for delivery boys to manage their assigned orders, track deliveries using Google Maps, and confirm arrivals with photos.

## Architecture

This app follows **Clean Architecture** principles with **BLoC** state management:

- **Domain Layer**: Entities, repositories (interfaces), and use cases
- **Data Layer**: Models, data sources, and repository implementations
- **Presentation Layer**: BLoC, pages, and widgets

## Features

- ✅ User authentication (Login)
- ✅ View assigned orders
- ✅ Start delivery trip
- ✅ Real-time location tracking with Google Maps
- ✅ Confirm arrival with photo capture
- ✅ Order status management

## Setup Instructions

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Configure Google Maps API Key

#### Android

1. Get your Google Maps API key from [Google Cloud Console](https://console.cloud.google.com/)
2. Add the following to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest>
    <application>
        <meta-data
            android:name="com.google.android.geo.API_KEY"
            android:value="YOUR_API_KEY_HERE"/>
    </application>
</manifest>
```

#### iOS

1. Add the following to `ios/Runner/AppDelegate.swift`:

```swift
import GoogleMaps

// In application:didFinishLaunchingWithOptions:
GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
```

2. Add to `ios/Runner/Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs location access to track deliveries</string>
<key>NSCameraUsageDescription</key>
<string>This app needs camera access to capture delivery photos</string>
```

### 3. Configure API Base URL

Update the base URL in `lib/core/constants/api_constants.dart`:

```dart
static const String baseUrl = 'https://your-api-url.com';
```

### 4. Update API Endpoints

Make sure your API endpoints match the expected format. The app expects:

- `POST /auth/login` - Returns user data with token
- `GET /orders` - Returns list of assigned orders
- `POST /orders/{id}/start-trip` - Starts a delivery trip
- `POST /orders/{id}/confirm-arrival` - Confirms arrival with photo
- `POST /orders/{id}/update-location` - Updates delivery location

## Project Structure

```
lib/
├── core/
│   ├── constants/
│   ├── errors/
│   ├── injection/
│   └── utils/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
└── presentation/
    ├── bloc/
    ├── pages/
    └── widgets/
```

## API Response Format

### Login Response
```json
{
  "id": "user_id",
  "name": "User Name",
  "email": "user@example.com",
  "phone": "+1234567890",
  "token": "jwt_token_here"
}
```

### Orders Response
```json
{
  "data": [
    {
      "id": "order_id",
      "order_number": "ORD-001",
      "customer_name": "John Doe",
      "customer_phone": "+1234567890",
      "pickup_location": {
        "latitude": 40.7128,
        "longitude": -74.0060,
        "address": "Pickup Address"
      },
      "delivery_location": {
        "latitude": 40.7589,
        "longitude": -73.9851,
        "address": "Delivery Address"
      },
      "status": "assigned",
      "assigned_at": "2024-01-01T00:00:00Z",
      "notes": "Optional notes"
    }
  ]
}
```

## Running the App

```bash
flutter run
```

## Dependencies

- `flutter_bloc` - State management
- `dio` - HTTP client
- `google_maps_flutter` - Google Maps integration
- `location` - Location services
- `image_picker` - Camera/photo capture
- `shared_preferences` - Local storage
- `get_it` - Dependency injection
- `equatable` - Value equality

## License

This project is licensed under the MIT License.
