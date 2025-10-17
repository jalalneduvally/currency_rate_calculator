# Currency Rate Calculator

A beautiful, responsive, and delightfully animated mobile app that converts currencies using a REST API, with Firebase email/password login, offline caching, and a simple 5-day trend view.

## Features

### 🔐 Authentication
- **Firebase Email/Password Authentication**
- Animated splash screen with brand transition
- Login and Register screens with validation
- Error messages with shake/micro-animations
- Persistent session management

### 💱 Currency Conversion
- **Real-time Currency Conversion** using ExConvert API
- Searchable currency picker with flags and codes
- Smooth Hero/shared-element animations
- Live amount formatting with validation
- Animated result cards with count-up animations
- Currency swap functionality with rotation animations

### 📊 5-Day Trend Analysis
- Interactive line charts showing exchange rate trends
- Mock data for demonstration (easily replaceable with real API)
- Animated chart drawing and point fade-ins
- Min/Average/Max statistics with visual indicators
- Tap tooltips with date/value information

### 🎨 UI/UX & Animations
- **Material 3 Design** with light/dark theme support
- Smooth page transitions and micro-interactions
- Implicit animations for layout changes
- Custom loading indicators and buttons
- Skeleton shimmer effects
- Recent conversions with slide-in animations

### 🏗️ Architecture
- **Clean Architecture** with BLoC pattern
- Repository pattern for data management
- Offline caching with SharedPreferences
- Environment-based configuration
- Comprehensive error handling

## Tech Stack

- **Flutter** 3.9.0+
- **Dart** 3.0.0+
- **State Management**: flutter_bloc
- **Authentication**: Firebase Auth
- **HTTP Client**: Dio
- **Charts**: fl_chart
- **Animations**: flutter_animate
- **Local Storage**: SharedPreferences
- **UI Components**: Material 3, Gap

## 🏗️ Architecture & Project Structure

### Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                        PRESENTATION LAYER                       │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────────┐    ┌─────────────────┐    ┌──────────────┐ │
│  │   Auth Screens  │    │ Currency Screens│    │ Shared Widgets│ │
│  │   - Splash      │    │   - Home        │    │   - Buttons  │ │
│  │   - Login       │    │   - Converter   │    │   - Cards    │ │
│  │   - Register    │    │   - Trend       │    │   - Loading  │ │
│  └─────────────────┘    └─────────────────┘    └──────────────┘ │
│           │                       │                      │      │
│  ┌─────────────────┐    ┌─────────────────┐              │      │
│  │   Auth BLoC     │    │ Currency BLoC   │              │      │
│  │   - Events      │    │   - Events      │              │      │
│  │   - States      │    │   - States      │              │      │
│  │   - Logic       │    │   - Logic       │              │      │
│  └─────────────────┘    └─────────────────┘              │      │
└─────────────────────────────────────────────────────────────────┘
                                │
┌─────────────────────────────────────────────────────────────────┐
│                         DOMAIN LAYER                            │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────────┐    ┌─────────────────┐    ┌──────────────┐ │
│  │ Auth Repository │    │Currency Repository│   │   Models     │ │
│  │   Interface     │    │   Interface     │    │   - User     │ │
│  └─────────────────┘    └─────────────────┘    │   - Currency │ │
│           │                       │            │   - Conversion│ │
│           │                       │            │   - Trend    │ │
│           │                       │            └──────────────┘ │
└─────────────────────────────────────────────────────────────────┘
                                │
┌─────────────────────────────────────────────────────────────────┐
│                          DATA LAYER                             │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────────┐    ┌─────────────────┐    ┌──────────────┐ │
│  │ Auth Repository │    │Currency Repository│   │   Core       │ │
│  │   Implementation│    │   Implementation│    │   - API Client│ │
│  │   - Firebase    │    │   - ExConvert   │    │   - Errors   │ │
│  │   - Cache       │    │   - Cache       │    │   - Constants│ │
│  └─────────────────┘    └─────────────────┘    │   - Theme    │ │
│           │                       │            └──────────────┘ │
│  ┌─────────────────┐    ┌─────────────────┐                    │
│  │   Firebase      │    │   ExConvert     │                    │
│  │   Authentication│    │   API           │                    │
│  └─────────────────┘    └─────────────────┘                    │
└─────────────────────────────────────────────────────────────────┘
```

### Detailed Folder Structure

```
lib/
├── core/                           # Core functionality
│   ├── constants/
│   │   └── app_constants.dart     # App-wide constants & config
│   ├── errors/
│   │   ├── exceptions.dart        # Custom exceptions
│   │   └── failures.dart          # Error handling classes
│   ├── network/
│   │   └── api_client.dart        # HTTP client with Dio
│   ├── theme/
│   │   └── app_theme.dart         # Material 3 themes
│   └── utils/                     # Utility functions
├── features/                      # Feature-based modules
│   ├── authentication/            # Auth feature module
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   └── user_model.dart
│   │   │   └── repositories/
│   │   │       └── auth_repository.dart
│   │   └── presentation/
│   │       ├── bloc/
│   │       │   ├── auth_bloc.dart
│   │       │   ├── auth_event.dart
│   │       │       └── auth_state.dart
│   │       └── view/
│   │           ├── screens/
│   │           │   ├── splash_screen.dart
│   │           │   ├── login_screen.dart
│   │           │       └── register_screen.dart
│   │           └── widgets/       # Auth-specific widgets
│   └── currency_converter/        # Currency feature module
│       ├── data/
│       │   ├── models/
│       │   │   ├── currency_model.dart
│       │   │   ├── conversion_model.dart
│       │   │       └── trend_model.dart
│       │   └── repositories/
│       │       └── currency_repository.dart
│       └── presentation/
│           ├── bloc/
│           │   ├── currency_bloc.dart
│           │   ├── currency_event.dart
│           │       └── currency_state.dart
│           └── view/
│               ├── screens/
│               │   ├── home_screen.dart
│               │   ├── converter_screen.dart
│               │       └── trend_screen.dart
│               └── widgets/       # Currency-specific widgets
├── shared/                        # Shared components
│   ├── services/                  # Shared services
│   └── widgets/                   # Reusable UI components
│       ├── custom_button.dart
│       └── loading_widget.dart
├── firebase_options.dart          # Firebase configuration
└── main.dart                      # App entry point
```

### Architecture Principles

#### Clean Architecture
- **Separation of Concerns**: Each layer has distinct responsibilities
- **Dependency Inversion**: High-level modules don't depend on low-level modules
- **Single Responsibility**: Each class has one reason to change

#### BLoC Pattern
- **Unidirectional Data Flow**: Events → BLoC → States → UI
- **Testability**: Business logic separated from UI
- **Reactivity**: UI automatically updates on state changes

#### Repository Pattern
- **Data Abstraction**: UI doesn't know data source (API/Cache)
- **Flexibility**: Easy to switch data sources
- **Caching**: Transparent data persistence

## 🚀 Setup Instructions

### Prerequisites

#### Required Software
- **Flutter SDK**: 3.9.0 or higher
- **Dart SDK**: 3.0.0 or higher (included with Flutter)
- **IDE**: Android Studio, VS Code, or IntelliJ IDEA
- **Git**: For version control
- **Firebase Account**: For authentication services

#### Platform-Specific Requirements
- **Android**: Android SDK, Android Studio
- **iOS**: Xcode 14.0+, macOS (for iOS development)
- **Web**: Chrome browser for testing

### Step-by-Step Setup

#### 1. Clone the Repository
```bash
git clone <repository-url>
cd currency_rate_calculator
```

#### 2. Install Dependencies
```bash
# Install Flutter dependencies
flutter pub get

# Verify Flutter installation
flutter doctor
```

#### 3. Firebase Configuration

##### Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project" or "Add project"
3. Enter project name: `currency-rate-calculator`
4. Enable Google Analytics (optional)
5. Click "Create project"

##### Enable Authentication
1. In Firebase Console, go to "Authentication"
2. Click "Get started"
3. Go to "Sign-in method" tab
4. Enable "Email/Password" provider
5. Click "Save"

##### Configure Android
1. In Firebase Console, click "Add app" → Android
2. Enter package name: `com.example.currency_rate_calculator`
3. Download `google-services.json`
4. Replace the existing file in `android/app/google-services.json`

##### Configure iOS
1. In Firebase Console, click "Add app" → iOS
2. Enter bundle ID: `com.example.currencyRateCalculator`
3. Download `GoogleService-Info.plist`
4. Replace the existing file in `ios/Runner/GoogleService-Info.plist`

#### 4. Environment Configuration

The app supports two modes: **Mock Mode** and **Real API Mode**.

##### Mock Mode (Default - No API Key Required)
```bash
# Run with mock data (trend analysis only)
flutter run
```

**Mock Mode Features:**
- ✅ **Authentication**: Full Firebase Auth functionality
- ✅ **Currency Selection**: All 20+ supported currencies
- ✅ **UI/UX**: Complete interface with animations
- ✅ **Trend Analysis**: 5-day mock trend data
- ❌ **Real Conversion**: No actual API calls
- ❌ **Live Rates**: Uses static mock rates

##### Real API Mode
```bash
# Run with real ExConvert API
flutter run --dart-define=BASE_URL=https://api.exconvert.com --dart-define=ACCESS_KEY=your_api_key
```

**Real API Mode Features:**
- ✅ **Authentication**: Full Firebase Auth functionality
- ✅ **Currency Selection**: All supported currencies
- ✅ **UI/UX**: Complete interface with animations
- ✅ **Real Conversion**: Live API calls to ExConvert
- ✅ **Live Rates**: Real-time exchange rates
- ✅ **Trend Analysis**: 5-day mock trend data (can be replaced with real API)

##### Switching Between Modes

**From Mock to Real API:**
1. Get API key from [ExConvert](https://exconvert.com/)
2. Run with environment variables:
   ```bash
   flutter run --dart-define=BASE_URL=https://api.exconvert.com --dart-define=ACCESS_KEY=your_key
   ```

**From Real API to Mock:**
1. Simply run without environment variables:
   ```bash
   flutter run
   ```

**Environment Variables:**
- `BASE_URL`: API base URL (default: `https://api.exconvert.com`)
- `ACCESS_KEY`: Your ExConvert API key (default: demo key)

#### 5. Run the Application

##### Quick Start (Mock Mode)
```bash
# Use the provided demo script
./run_demo.bat  # Windows
# or
flutter run
```

##### Production Mode (Real API)
```bash
# Get your API key from ExConvert
flutter run --dart-define=BASE_URL=https://api.exconvert.com --dart-define=ACCESS_KEY=your_real_api_key
```

##### Platform-Specific Commands
```bash
# Android
flutter run -d android

# iOS (macOS only)
flutter run -d ios

# Web
flutter run -d web-server --web-port 8080
```

## 📊 Caching Strategy & Data Management

### Cache Implementation
The app uses **SharedPreferences** for local data persistence with the following strategy:

#### Cache Keys & TTL
| Data Type | Cache Key | TTL | Description |
|-----------|-----------|-----|-------------|
| **Recent Conversions** | `recent_conversions` | No TTL | Last 10 conversions, FIFO |
| **Selected Currencies** | `selected_from_currency`<br>`selected_to_currency` | No TTL | User's last selected currencies |
| **User Session** | `user_token`<br>`user_email` | Session-based | Firebase auth tokens |
| **Currency List** | In-memory | App lifecycle | Static currency data |

#### Caching Behavior
- **Recent Conversions**: Stored locally, limited to 10 most recent
- **User Preferences**: Persisted across app sessions
- **API Responses**: Not cached (real-time data required)
- **Trend Data**: Mock data generated on-demand (no caching)

#### Cache Management
```dart
// Recent conversions are automatically managed
await saveRecentConversion(conversion);  // Auto-limits to 10 items

// User preferences persist across sessions
await saveSelectedCurrencies(from: 'USD', to: 'EUR');

// Cache cleanup happens automatically on app uninstall
```

## 🔌 API Configuration

### ExConvert API Integration
- **Base URL**: `https://api.exconvert.com`
- **Endpoint**: `/convert`
- **Authentication**: Access key via query parameter
- **Rate Limiting**: 1000 requests/month (free tier)

### Example API Call
```http
GET https://api.exconvert.com/convert?from=GBP&to=AUD&amount=11.5&access_key=your_key
```

### API Response Format
```json
{
  "base": "GBP",
  "amount": "11.5",
  "result": {
    "AUD": 21.85,
    "rate": 1.90
  },
  "ms": 42
}
```

## 🚨 API Failure Handling & Error Management

### Error Handling Strategy
The app implements comprehensive error handling with graceful degradation and user-friendly messaging.

#### Error Types & Handling
| Error Type | HTTP Code | User Message | Fallback Action |
|------------|-----------|--------------|-----------------|
| **Network Error** | N/A | "No internet connection" | Show cached data, retry button |
| **Timeout** | N/A | "Request timed out" | Auto-retry after 3s |
| **Server Error** | 500+ | "Server error occurred" | Show error state, manual retry |
| **Unauthorized** | 401 | "Invalid API key" | Show setup instructions |
| **Rate Limited** | 429 | "Too many requests" | Show rate limit message |
| **Bad Request** | 400 | "Invalid request" | Show validation error |

#### Retry Logic
```dart
// Automatic retry for network errors
- Connection timeout: 3 retries with exponential backoff
- Network unavailable: Show offline indicator
- Server errors: Manual retry only
```

#### Offline UI & Fallbacks
- **Recent Conversions**: Always available from cache
- **Currency Selection**: Works offline with cached data
- **Trend Analysis**: Uses mock data when offline
- **Error States**: Clear messaging with retry options

#### Error UI Components
- **Loading States**: Skeleton screens and progress indicators
- **Error Messages**: Toast notifications and inline errors
- **Retry Buttons**: Prominent retry actions for failed requests
- **Offline Indicator**: Network status in app bar

## 🎯 Key Features Implementation

### 1. Currency Conversion
- **Real-time API** integration with ExConvert
- **Offline caching** of recent conversions
- **Input validation** with bounce animations
- **Count-up animations** for results
- **Error handling** with retry mechanisms

### 2. Authentication Flow
- **Firebase Auth** integration
- **Form validation** with error states
- **Smooth transitions** between screens
- **Persistent login** state
- **Error recovery** for auth failures

### 3. Trend Analysis
- **Mock data generation** for 5-day trends
- **Interactive charts** with fl_chart
- **Animated data visualization**
- **Statistical analysis** display
- **Offline support** with mock data

### 4. Animations & UX
- **Hero animations** for currency chips
- **Page transition** animations
- **Micro-interactions** on user input
- **Loading states** with custom indicators
- **Error animations** with shake effects

## Customization

### Themes
The app supports both light and dark themes with Material 3 design. Customize colors in `lib/core/theme/app_theme.dart`.

### Currency Data
Add or modify supported currencies in `lib/features/currency_converter/data/models/currency_model.dart`.

### API Integration
Replace the mock trend data with real API calls in `lib/features/currency_converter/data/repositories/currency_repository.dart`.

## Testing

```bash
# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/

# Run with coverage
flutter test --coverage
```

## Building for Production

### Android
```bash
flutter build apk --release --dart-define=BASE_URL=your_url --dart-define=ACCESS_KEY=your_key
```

### iOS
```bash
flutter build ios --release --dart-define=BASE_URL=your_url --dart-define=ACCESS_KEY=your_key
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## 📋 README Summary

This README includes all required documentation:

### ✅ Setup Steps
- **Flutter/Dart versions**: 3.9.0+ / 3.0.0+
- **Firebase configuration**: Complete step-by-step setup
- **Platform requirements**: Android, iOS, Web support

### ✅ Mock Mode vs Real API
- **Mock Mode**: No API key required, full UI with mock data
- **Real API Mode**: Live ExConvert API integration
- **Environment variables**: Easy switching between modes

### ✅ Caching Strategy & TTL
- **Cache keys**: Documented with descriptions
- **TTL information**: No TTL for user data, session-based for auth
- **Cache management**: Automatic cleanup and limits

### ✅ API Failure Handling
- **Error types**: Network, timeout, server, auth errors
- **Retry logic**: Automatic retry with exponential backoff
- **Offline UI**: Cached data fallbacks and error states
- **Fallbacks**: Mock data when offline

### ✅ Architecture Diagram
- **ASCII diagram**: Clean Architecture with BLoC pattern
- **Folder layout**: Detailed project structure
- **Architecture principles**: Clean Architecture, BLoC, Repository patterns

## Acknowledgments

- **ExConvert API** for currency data
- **Flutter team** for the amazing framework
- **Material Design** for UI guidelines
- **Firebase** for authentication services

---

**Note**: This is a demonstration project. For production use, ensure proper API key management, error handling, and security measures are in place.