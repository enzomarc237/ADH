# iFlow Context for AI Design Inspiration Hub

## Project Overview

The AI Design Inspiration Hub is a macOS desktop application built with Flutter that serves as a centralized repository for UI design screenshots and wireframes. Its primary purpose is to provide design inspiration for AI agents through a secure Model Context Protocol (MCP) server.

### Core Features

1. **Image Management**: Upload, organize, and manage UI screenshots and wireframes with metadata (titles, descriptions, tags, categories)
2. **Advanced Search**: Filter screenshots by tags, categories, keywords, and date ranges
3. **Automated Analysis**: Extract color palettes, layout information, and design specifications using a custom image analysis engine
4. **MCP Server**: Expose design data to AI agents via a secure API with API key authentication
5. **Native macOS UI**: Built with macos_ui for authentic macOS look and feel
6. **Data Export**: Export library or selected items to JSON format
7. **Menubar Integration**: Quick access via macOS menubar icon
8. **Local Storage**: All data stored locally with SQLite database

### Technology Stack

- **Frontend**: Flutter with macos_ui package
- **Database**: SQLite (via sqflite_common_ffi)
- **State Management**: Provider pattern
- **HTTP Server**: Shelf and Shelf Router
- **Image Analysis**: Custom engine using the `image` package
- **Platform Integration**: tray_manager, window_manager

## Project Structure

```
lib/
├── main.dart                 # Application entry point
├── models/                   # Data models
│   ├── screenshot.dart
│   ├── design_specification.dart
│   ├── tag.dart
│   └── category.dart
├── providers/                # State management
│   ├── screenshot_provider.dart
│   └── settings_provider.dart
├── repositories/             # Data access layer
│   └── screenshot_repository.dart
├── screens/                  # UI screens
│   ├── home_screen.dart
│   ├── screenshot_detail_screen.dart
│   └── settings_screen.dart
├── services/                 # Business logic
│   ├── database_service.dart
│   ├── file_storage_service.dart
│   ├── image_analysis_service.dart
│   ├── mcp_server_service.dart
│   └── export_service.dart
└── widgets/                  # Reusable UI components
    └── screenshot_grid.dart
```

## Building and Running

### Prerequisites
- macOS Ventura (13.0) or later
- Flutter 3.0 or later

### Setup Commands
```bash
# Install dependencies
flutter pub get

# Generate code (for JSON serialization)
flutter pub run build_runner build --delete-conflicting-outputs

# Run the application
flutter run -d macos
```

### Development Commands
```bash
# Run tests
flutter test

# Code generation (when models change)
flutter pub run build_runner watch --delete-conflicting-outputs
```

## MCP Server API

The MCP server exposes three main tools for AI agents:

1. **listScreenshots**: Retrieve paginated and filtered lists of screenshots
2. **getScreenshotMetadata**: Get detailed metadata for specific screenshots
3. **getDesignSpecifications**: Access AI-parsable design specifications

### Example Requests

**List Screenshots**
```json
POST /mcp/list-screenshots
Headers: {
  "Authorization": "Bearer YOUR_API_KEY"
}
Body: {
  "filter": {
    "tags": ["mobile", "login"],
    "categories": ["Authentication"],
    "title_query": "login",
    "date_from": "2024-01-01T00:00:00Z",
    "date_to": "2024-12-31T23:59:59Z"
  },
  "pagination": {
    "limit": 20,
    "offset": 0
  }
}
```

**Get Design Specifications**
```json
POST /mcp/get-design-specifications
Headers: {
  "Authorization": "Bearer YOUR_API_KEY"
}
Body: {
  "screenshot_id": "uuid-here"
}
```

## Development Conventions

### Code Style
- Follow Flutter's official style guide
- Use meaningful variable and function names
- Prefer descriptive names over abbreviations
- Use null safety features appropriately

### State Management
- Use Provider for state management
- Separate business logic from UI components
- Keep providers focused on specific domains

### Data Models
- Use json_annotation for JSON serialization
- Generate code with build_runner
- Keep models immutable when possible

### Error Handling
- Handle errors gracefully with user-friendly messages
- Log errors appropriately for debugging
- Use try-catch blocks for async operations

## Architecture Patterns

### Layered Architecture
1. **UI Layer** (screens, widgets): Handles user interaction and display
2. **State Management Layer** (providers): Manages application state
3. **Business Logic Layer** (services): Implements core functionality
4. **Data Access Layer** (repositories): Handles data persistence
5. **Data Layer** (models): Defines data structures

### Key Design Decisions
- **Local Storage**: All data is stored locally for privacy and security
- **MCP Server**: Uses Shelf for a lightweight HTTP server implementation
- **Image Analysis**: Custom engine for basic analysis with placeholders for future ML integration
- **Native UI**: Uses macos_ui package for authentic macOS experience

## Future Enhancements
- Advanced UI component detection using ML models
- OCR for text recognition and typography analysis
- Font family identification
- Spacing and grid system detection
- Cloud synchronization (optional)
- Team collaboration features
- Plugin system for extensibility