# Architecture

## Overview

FakeStore is a dual-platform e-commerce app with parallel Android and iOS implementations. Both follow MVVM + Repository architecture, sharing the same backend API ([fakestoreapi.com](https://fakestoreapi.com)).

## Layered Architecture

```
┌─────────────────────────────────────────┐
│  UI Layer                               │
│  Screens (Views) ← ViewModels           │
│  Components, Theme, Navigation          │
├─────────────────────────────────────────┤
│  Domain Layer                           │
│  Models (Product, CartItem, User, Order)│
├─────────────────────────────────────────┤
│  Data Layer                             │
│  Repositories (behind interfaces)       │
│  ├── Remote: API Client + DTOs          │
│  └── Local: Database + Entities         │
└─────────────────────────────────────────┘
```

## Data Flow

```
View → ViewModel → Repository → API/Database
                 ↑              ↓
                 └── Domain Model ←── DTO mapping
```

## Platform Comparison

| Concept | Android | iOS |
|---------|---------|-----|
| UI Framework | Jetpack Compose | SwiftUI |
| State Management | StateFlow | @Observable |
| DI | Hilt | Manual init injection |
| Networking | Retrofit + OkHttp | URLSession (actor) |
| Local DB | Room | SwiftData |
| Serialization | kotlinx.serialization | Codable |
| Navigation | Compose Navigation | NavigationStack |
| Testing | JUnit5 + MockK + Turbine | XCTest + protocol mocks |

## Key Design Decisions

### Repository Interfaces/Protocols
All repositories are accessed through interfaces (Android) / protocols (iOS). Concrete implementations are:
- Injected via Hilt `@Binds` on Android
- Passed via init parameters on iOS

This enables unit testing with mocks without modifying production code paths.

### DTO → Domain Mapping
API responses are deserialized into DTOs (Data Transfer Objects), then mapped to domain models. This insulates the app from API changes and keeps domain models clean.

### Cart is In-Memory
CartRepository stores items in memory only (no persistence). This is intentional — cart state is ephemeral.

### Accessibility-First
Every interactive element has a `testTag` (Android) / `accessibilityIdentifier` (iOS) following the `screen_element_variant` naming convention. These serve dual purpose: accessibility support and test automation hooks.
