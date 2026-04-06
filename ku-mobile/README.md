# KU Food Delivery Mobile App

[![Flutter Version](https://img.shields.io/badge/Flutter-3.10.1-02569B?logo=flutter)](https://flutter.dev)
[![Dart Version](https://img.shields.io/badge/Dart-3.9.1-0175C2?logo=dart)](https://dart.dev)
[![Clean Architecture](https://img.shields.io/badge/Architecture-Clean-blue)](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)

A food delivery mobile application for Kasetsart University students and staff, built with Flutter using Clean Architecture principles.

## 📋 Table of Contents

- [Overview](#-overview)
- [Architecture](#-architecture)
- [Tech Stack](#-tech-stack)
- [Project Structure](#-project-structure)
- [Data Flow](#-data-flow)
- [Getting Started](#-getting-started)
- [Development Guidelines](#-development-guidelines)
- [Available Features](#-available-features)
- [Environment Configuration](#-environment-configuration)

## 🎯 Overview

KU Food Delivery is a mobile application for ordering food within the university campus, featuring:

- 🔐 Multi-method Authentication (Email/Password, Google Sign-In)
- 👤 User Profile Management
- 🍔 Food Ordering System
- 🚚 Real-time Order Tracking (WebSocket)
- 💳 Payment Integration
- 📊 Order History

## 🏗 Architecture

This project follows **Clean Architecture** principles with clear separation of concerns across three main layers:

```
┌─────────────────────────────────────────┐
│         Presentation Layer              │
│  (UI, Widgets, Controllers, State)      │
│         ↓ Riverpod State                │
└─────────────────────────────────────────┘
              ↓
┌─────────────────────────────────────────┐
│          Domain Layer                   │
│  (Entities, UseCases, Repositories)     │
│      Business Logic & Rules             │
└─────────────────────────────────────────┘
              ↓
┌─────────────────────────────────────────┐
│           Data Layer                    │
│  (Models, DataSources, API, Storage)    │
└─────────────────────────────────────────┘
```

### Architecture Principles

1. **Dependency Inversion**: Outer layers depend on inner layers
2. **Single Responsibility**: Each class has one job
3. **Separation of Concerns**: Business logic separated from UI
4. **Testability**: Easy to unit test every layer

## 🛠 Tech Stack

### Core

- **Flutter 3.10.1** - UI Framework
- **Dart 3.9.1** - Programming Language

### State Management

- **Riverpod 2.6.1** - State management with code generation
- **Freezed 2.4.6** - Immutable classes & union types

### Dependency Injection

- **GetIt 8.0.3** - Service locator pattern

### Navigation

- **GoRouter 15.1.2** - Declarative routing

### Network

- **Dio 5.4.0** - HTTP client
- **Socket.IO 1.0.2** - WebSocket for real-time
- **Internet Connection Checker** - Network connectivity

### Authentication

- **Google Sign-In 6.2.1** - OAuth integration

### Storage

- **Flutter Secure Storage 10.0.0** - Secure token storage
- **Shared Preferences 2.2.2** - Local preferences

### UI Components

- **ScreenUtil 5.9.0** - Responsive design
- **Google Fonts 6.1.0** - Typography
- **Iconsax Flutter 1.0.1** - Icon library
- **Flutter SVG 2.0.17** - SVG support
- **Cached Network Image 3.3.1** - Image caching

## 📁 Project Structure

```
lib/
├── core/                          # Shared core functionality
│   ├── config/                    # App configuration
│   │   └── app_config.dart        # Environment & API endpoints
│   ├── constants/                 # ✨ Centralized constants
│   │   ├── api_constants.dart     # API endpoint URLs
│   │   ├── storage_keys.dart      # Storage keys
│   │   └── app_constants.dart     # App-wide constants
│   ├── di/                        # Dependency injection
│   │   └── service_locator.dart   # GetIt configuration
│   ├── error/                     # Error handling
│   │   ├── exceptions.dart        # ✨ Custom exceptions
│   │   ├── failures.dart          # ✨ Freezed failures
│   │   └── result.dart            # Result type
│   ├── extensions/                # ✨ Dart extensions
│   │   ├── context_extensions.dart
│   │   ├── string_extensions.dart
│   │   └── datetime_extensions.dart
│   ├── models/                    # Shared models
│   ├── network/                   # Network layer
│   │   └── dio_client.dart
│   ├── providers/                 # Global Riverpod providers
│   ├── services/                  # Global services
│   ├── storage/                   # Storage abstraction
│   ├── theme/                     # App theming
│   ├── utils/                     # Utility functions
│   ├── value_objects/             # ✨ Value objects
│   │   ├── email.dart             # Email validation
│   │   ├── password.dart          # Password validation
│   │   ├── phone_number.dart      # Phone validation
│   │   └── token_validator.dart   # JWT validation
│   └── widgets/                   # Shared widgets
│
├── features/                      # Feature modules
│   ├── auth/                      # ✨ Authentication (Refactored)
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── auth_datasource.dart           # Abstract
│   │   │   │   ├── auth_local_datasource.dart     # ✨ Storage
│   │   │   │   ├── auth_remote_datasource.dart    # ✨ API
│   │   │   │   └── auth_mock_datasource.dart      # Mock
│   │   │   ├── models/            # DTOs
│   │   │   │   └── token_response.dart
│   │   │   └── repositories/      # Implementations
│   │   │       └── auth_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/          # Business entities
│   │   │   │   └── token.dart
│   │   │   ├── repositories/      # Repository interfaces
│   │   │   │   └── auth_repository.dart
│   │   │   └── usecase/           # ✨ Business use cases
│   │   │       ├── login_usecase.dart
│   │   │       ├── login_google_usecase.dart
│   │   │       ├── check_auth_status_usecase.dart  # ✨
│   │   │       ├── logout_usecase.dart             # ✨
│   │   │       └── refresh_token_usecase.dart      # ✨
│   │   └── presentation/
│   │       ├── controllers/
│   │       │   └── auth_controller.dart            # ✨ Clean
│   │       ├── pages/
│   │       │   └── login_page.dart
│   │       ├── state/             # ✨ State management
│   │       │   └── auth_state.dart                 # ✨ Freezed
│   │       └── widgets/
│   │
│   ├── profile/                   # Profile management
│   ├── home/                      # Home & Dashboard
│   └── [future_features]/         # Planned features
│       ├── menu/                  # Food menu
│       ├── cart/                  # Shopping cart
│       ├── order/                 # Order management
│       └── payment/               # Payment processing
│
└── main.dart                      # Application entry point
```

### Layer Responsibilities

#### Presentation Layer

- Display UI and handle user interactions
- Manage state with Riverpod
- No business logic (delegates to UseCases)
- Uses **Freezed union types** for state

#### Domain Layer (Pure Dart)

- Contains business entities
- Defines repository interfaces
- Implements business use cases
- Independent of frameworks

#### Data Layer

- Handles external data sources (API, Storage)
- Implements repositories
- Converts DTOs ↔ Entities
- Manages errors and exceptions

## 🔄 Data Flow

### Complete Request-Response Flow

```
┌──────────┐     ┌──────────┐     ┌──────────┐     ┌──────────┐     ┌──────────┐
│   User   │────>│  Widget  │────>│Controller│────>│ UseCase  │────>│Repository│
│  Action  │     │          │     │          │     │          │     │Interface │
└──────────┘     └──────────┘     └──────────┘     └──────────┘     └──────────┘
                                                                            │
                                                                            ↓
┌──────────┐     ┌──────────┐     ┌──────────┐     ┌──────────┐     ┌──────────┐
│    UI    │<────│  Widget  │<────│Controller│<────│ UseCase  │<────│Repository│
│  Update  │     │ (Rebuild)│     │  State   │     │  Result  │     │   Impl   │
└──────────┘     └──────────┘     └──────────┘     └──────────┘     └──────────┘
                                                                            ↑
                                                                            │
┌──────────┐     ┌──────────┐     ┌──────────┐     ┌──────────┐     ┌──────────┐
│   API    │────>│  Remote  │────>│Repository│     │  Local   │<────│ Storage  │
│ Response │     │DataSource│     │   Impl   │     │DataSource│     │          │
└──────────┘     └──────────┘     └──────────┘     └──────────┘     └──────────┘
```

### Example: Login Flow

```
1. User taps Login button
   └─> LoginButton Widget

2. Widget calls Controller
   └─> authController.login(email, password)

3. Controller delegates to UseCase
   └─> LoginUseCase(emailInput, passwordInput)

4. UseCase validates with Value Objects
   └─> Email.create(emailInput)
   └─> Password.create(passwordInput)

5. UseCase calls Repository
   └─> AuthRepository.loginEmail(email, password)

6. Repository calls Remote DataSource
   └─> AuthRemoteDataSource.login(email, password)

7. Remote DataSource makes API call
   └─> POST /api/v1/auth/login
   └─> Returns TokenResponse (DTO)

8. Repository converts DTO to Entity
   └─> tokenResponse.toEntity() → Token

9. Repository saves to Local DataSource
   └─> AuthLocalDataSource.saveToken(token)

10. Repository wraps in Result
    └─> Result.success(token) or Result.failure(failure)

11. UseCase returns Result to Controller

12. Controller updates State
    └─> state = AuthState.authenticated()

13. Riverpod notifies listeners

14. Widgets rebuild
    └─> Navigate to HomePage
```

### Key Patterns

#### 1. Value Objects for Validation

```dart
// Domain logic encapsulated in Value Objects
final email = Email.create('user@example.com');  // Validates
final password = Password.create('secret123');   // Validates

// Used in UseCase
final result = await loginUseCase(
  emailInput: email.value,
  passwordInput: password.value,
);
```

#### 2. Result Type for Error Handling

```dart
// Explicit success/error handling
final result = await repository.login(email, password);

result.when(
  success: (token) => print('Login successful'),
  error: (failure) => print('Login failed: ${failure.userMessage}'),
);
```

#### 3. Freezed Union Types for State

```dart
@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = _Initial;
  const factory AuthState.loading() = _Loading;
  const factory AuthState.authenticated() = _Authenticated;
  const factory AuthState.unauthenticated() = _Unauthenticated;
  const factory AuthState.error(String message) = _Error;
}

// Pattern matching in UI
authState.when(
  initial: () => SplashScreen(),
  loading: () => LoadingIndicator(),
  authenticated: () => HomePage(),
  unauthenticated: () => LoginPage(),
  error: (msg) => ErrorWidget(msg),
);
```

#### 4. Separation of DataSources

```dart
// Local DataSource: Storage operations
class AuthLocalDataSource {
  Future<Token?> getToken();
  Future<void> saveToken(Token token);
  Future<void> clearToken();
}

// Remote DataSource: API calls
class AuthRemoteDataSource {
  Future<TokenResponse> login(email, password);
  Future<TokenResponse> googleLogin(idToken);
  Future<void> logout();
}

// Repository: Coordination
class AuthRepositoryImpl {
  final AuthLocalDataSource _local;
  final AuthRemoteDataSource _remote;

  Future<Result<Token>> login(email, password) async {
    // 1. Call remote
    final response = await _remote.login(email, password);

    // 2. Save locally
    await _local.saveToken(response.toEntity());

    // 3. Return result
    return Result.success(token);
  }
}
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.10.1+
- Dart SDK 3.9.1+
- Android Studio / Xcode (for builds)
- VS Code with Flutter extension (recommended)

### Installation

```bash
# 1. Clone repository
git clone <repository-url>
cd mobile_app

# 2. Install dependencies
flutter pub get

# 3. Run code generation
flutter pub run build_runner build --delete-conflicting-outputs

# 4. Configure Google Sign-In
# Follow: GOOGLE_SIGN_IN_SETUP.md

# 5. Run the app
flutter run
```

### Development Mode

The app uses **Mock DataSources** in `Environment.dev`:

- No backend API required
- Uses test data from `*_mock_datasource.dart`
- Perfect for UI development and testing

```bash
# Development (Mock data)
flutter run

# Staging (Staging API)
flutter run --dart-define=ENV=staging

# Production
flutter run --dart-define=ENV=prod
```

## 📖 Development Guidelines

### 1. Creating a New Feature

Follow this structure for consistency:

```bash
features/[feature_name]/
├── data/
│   ├── datasources/
│   │   ├── [feature]_datasource.dart          # Abstract
│   │   ├── [feature]_local_datasource.dart    # Storage
│   │   ├── [feature]_remote_datasource.dart   # API
│   │   └── [feature]_mock_datasource.dart     # Mock
│   ├── models/
│   │   └── [model]_response.dart              # DTO
│   └── repositories/
│       └── [feature]_repository_impl.dart
├── domain/
│   ├── entities/
│   │   └── [entity].dart                      # Business object
│   ├── repositories/
│   │   └── [feature]_repository.dart          # Interface
│   └── usecase/
│       ├── [action]_usecase.dart              # Business logic
│       └── ...
└── presentation/
    ├── controllers/
    │   └── [feature]_controller.dart          # State management
    ├── pages/
    │   └── [feature]_page.dart                # Full screen
    ├── state/
    │   └── [feature]_state.dart               # Freezed state
    └── widgets/
        └── [widget].dart                       # Reusable UI
```

### 2. Development Steps

#### Step 1: Define Domain

```dart
// 1. Create Entity
@freezed
class Product with _$Product {
  const factory Product({
    required String id,
    required String name,
    required double price,
  }) = _Product;
}

// 2. Define Repository Interface
abstract class ProductRepository {
  Future<Result<List<Product>>> getProducts();
}

// 3. Create UseCase
class GetProductsUseCase {
  final ProductRepository repository;

  GetProductsUseCase(this.repository);

  Future<Result<List<Product>>> call() {
    return repository.getProducts();
  }
}
```

#### Step 2: Implement Data Layer

```dart
// 1. Create DTO
@freezed
class ProductResponse with _$ProductResponse {
  const factory ProductResponse({
    required String id,
    required String name,
    required double price,
  }) = _ProductResponse;

  factory ProductResponse.fromJson(Map<String, dynamic> json) =>
      _$ProductResponseFromJson(json);

  Product toEntity() => Product(id: id, name: name, price: price);
}

// 2. Create DataSources
class ProductRemoteDataSource {
  Future<List<ProductResponse>> getProducts() async {
    final response = await dioClient.get(ApiConstants.products);
    return (response.data as List)
        .map((json) => ProductResponse.fromJson(json))
        .toList();
  }
}

// 3. Implement Repository
class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource _remote;

  @override
  Future<Result<List<Product>>> getProducts() async {
    try {
      final dtos = await _remote.getProducts();
      return Result.success(dtos.map((dto) => dto.toEntity()).toList());
    } on ServerException catch (e) {
      return Result.failure(Failure.server(message: e.message));
    }
  }
}
```

#### Step 3: Build Presentation

```dart
// 1. Define State
@freezed
class ProductState with _$ProductState {
  const factory ProductState.initial() = _Initial;
  const factory ProductState.loading() = _Loading;
  const factory ProductState.loaded(List<Product> products) = _Loaded;
  const factory ProductState.error(String message) = _Error;
}

// 2. Create Controller
@riverpod
class ProductController extends _$ProductController {
  @override
  ProductState build() => const ProductState.initial();

  Future<void> loadProducts() async {
    state = const ProductState.loading();

    final useCase = GetProductsUseCase(sl<ProductRepository>());
    final result = await useCase();

    state = result.when(
      success: (products) => ProductState.loaded(products),
      error: (failure) => ProductState.error(failure.userMessage),
    );
  }
}

// 3. Build UI
class ProductListPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(productControllerProvider);

    return Scaffold(
      body: state.when(
        initial: () => Center(child: Text('Press refresh')),
        loading: () => Center(child: CircularProgressIndicator()),
        loaded: (products) => ListView.builder(
          itemCount: products.length,
          itemBuilder: (context, index) => ProductCard(products[index]),
        ),
        error: (message) => ErrorView(message),
      ),
    );
  }
}
```

#### Step 4: Register Dependencies

```dart
// lib/core/di/service_locator.dart
void _initProductFeature() {
  // DataSources
  sl.registerLazySingleton<ProductDataSource>(
    () => _useMocks
        ? ProductMockDataSource()
        : ProductRemoteDataSource(dioClient: sl()),
  );

  // Repository
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(remoteDataSource: sl()),
  );
}
```

#### Step 5: Generate Code

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3. Code Style

```dart
// ✅ Good - Use Value Objects
final email = Email.create('user@example.com');

// ❌ Bad - Raw strings
Future<void> login(String email, String password) { ... }

// ✅ Good - Freezed state
@freezed
class AuthState with _$AuthState {
  const factory AuthState.authenticated() = _Authenticated;
}

// ❌ Bad - Manual state
class AuthState {
  final bool isAuthenticated;
  AuthState copyWith(...) { ... }
}

// ✅ Good - Use UseCases in Controller
final useCase = LoginUseCase(repository);
final result = await useCase(email, password);

// ❌ Bad - Business logic in Controller
if (!_isValidEmail(email)) { ... }
```

### 4. Testing Strategy

```dart
// Unit test UseCase
test('LoginUseCase validates email', () async {
  final useCase = LoginUseCase(mockRepository);

  final result = await useCase(
    emailInput: 'invalid-email',
    passwordInput: 'password',
  );

  expect(result.isFailure, true);
});

// Widget test
testWidgets('Login page shows error on invalid input', (tester) async {
  await tester.pumpWidget(MaterialApp(home: LoginPage()));

  await tester.enterText(find.byKey(Key('email')), 'invalid');
  await tester.tap(find.byKey(Key('login')));
  await tester.pump();

  expect(find.text('Invalid email format'), findsOneWidget);
});
```

## ✅ Available Features

### Implemented

- [x] Email/Password Authentication
- [x] Google Sign-In
- [x] Auto-login (Token persistence)
- [x] User Profile Management (View)
- [x] Home Dashboard

### Planned

- [ ] Menu Browsing & Search
- [ ] Shopping Cart
- [ ] Order Creation & Management
- [ ] Payment Integration
- [ ] Real-time Order Tracking
- [ ] Order History
- [ ] Push Notifications

## 🌍 Environment Configuration

Configure environment in `app_config.dart`:

```dart
// Development
AppConfig().setEnvironment(Environment.dev);

// Staging
AppConfig().setEnvironment(Environment.staging);

// Production
AppConfig().setEnvironment(Environment.prod);
```

Or via command line:

```bash
flutter run --dart-define=ENV=prod
```

## 📚 Additional Documentation

### Setup Guides

- [Google Sign-In Setup](GOOGLE_SIGN_IN_SETUP.md)
- [Google Sign-In iOS Setup](GOOGLE_SIGN_IN_IOS_SETUP.md)

### Architecture & Development

- **[Architecture Deep Dive](docs/ARCHITECTURE.md)** - Clean Architecture explained
- **[Development Guide](docs/DEVELOPMENT_GUIDE.md)** - Step-by-step development
- **[Flow Documentation](docs/FLOWS.md)** - Application flows with diagrams
- **[Providers Guide](docs/PROVIDERS.md)** - Riverpod provider patterns and re-exports

### Project Management

- **[Project Summary](docs/PROJECT_SUMMARY.md)** - Project overview and status
- **[Project Improvement](docs/PROJECT_IMPROVEMENT.md)** - Refactoring guidelines
- **[Refactoring Checklist](docs/REFACTORING_CHECKLIST.md)** - Task breakdown

## 🤝 Contributing

1. Create feature branch: `git checkout -b feature/amazing-feature`
2. Follow architecture guidelines above
3. Write tests for new features
4. Commit changes: `git commit -m 'feat: add amazing feature'`
5. Push to branch: `git push origin feature/amazing-feature`
6. Open Pull Request

### Commit Message Format

```
type(scope): description

types: feat, fix, docs, style, refactor, test, chore
```

## 📄 License

This project is licensed under the MIT License.

## 👥 Team

- **Development Team**: [Your Team Name]
- **Project Lead**: [Name]

---

**Built with ❤️ using Flutter & Clean Architecture**
