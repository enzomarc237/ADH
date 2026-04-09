# AGENT.md - AI Design Inspiration Hub

## Build/Lint/Test Commands
```bash
flutter run -d macos                # Run debug build
flutter test                         # Run all tests
flutter test test/models/screenshot_test.dart  # Run single test
flutter analyze                      # Lint/static analysis (0 errors)
flutter format lib/                  # Format code
flutter pub run build_runner build --delete-conflicting-outputs  # Code generation
flutter build macos --release        # Production build
```

## Codebase Structure
```
lib/
├── theme/              # Design system (AppTheme, AppColors, AppShadows, AppBlurs, AppInteractions)
├── widgets/            # 30+ modern UI components (app_button, app_card, app_modal, etc.)
├── screens/            # Home, Settings, Detail, DesignSystemDemo
├── providers/          # Riverpod state management (screenshot, settings, MCP server)
├── repositories/       # Data layer (ScreenshotRepository)
├── services/           # Business logic (Database, FileStorage, ImageAnalysis, LLM, MCP)
├── models/             # Data classes (Screenshot, Category, Tag, DesignSpec)
└── main.dart          # Entry point

Key Databases:
- SQLite (sqflite_common_ffi): Screenshots, categories, tags, metadata
- File Storage: Images at ~/ADH-Library/ (configurable)

State Management:
- Riverpod (flutter_riverpod ^2.4.0): Providers for screenshots, settings, MCP server
- Data flow: UI → Provider → Repository → Database/FileStorage services
```

## Design System (NEW - ✅ COMPLETE)
- **Color System**: Semantic colors (primaryAccent, baseBackground, elevatedLayerTwo, textPrimary, etc.)
- **Elevation System**: 5 levels with context-aware light/dark shadows via AppShadows
- **Typography**: 10 scales (Display, Heading 1-4, Body, Caption, Code) with proper line heights
- **Spacing**: 7 tokens (XS 4px → XXXL 48px)
- **Border Radius**: 5 variants (4px → 20px) 
- **Blur Effects**: Glassmorphic modals, navigation, overlay blurs via AppBlurs
- **Interactions**: 150ms micro, 200ms scale, 300ms large transitions with proper curves

Components:
- Buttons (3 variants), Cards, Forms (TextInput, Toggle, Dropdown)
- Modals, Toast, Empty/Error/Loading states, Badges, Context menu, Settings sections
- See DESIGN_SYSTEM.md for complete reference

## ✅ **LLM Integration - COMPLETED**

### **LLM Providers Supported**
- **OpenAI GPT-4o/GPT-4o-mini/GPT-4-turbo**: Vision API for image analysis
- **Google Gemini 1.5 Pro/Flash/1.0 Pro**: Multimodal capabilities

### **LLM Configuration (Settings Screen)**
- **Provider Selection**: Dropdown to choose OpenAI or Gemini
- **API Keys**: Secure storage for both providers
  - OpenAI: `sk-...` format
  - Gemini: `AIza...` format
- **Model Selection**: Provider-specific model dropdowns
  - OpenAI: GPT-4o, GPT-4o-mini, GPT-4-turbo
  - Gemini: Gemini 1.5 Pro, Gemini 1.5 Flash, Gemini 1.0 Pro

### **LLM-Powered Analysis Features**
- **OCR (Optical Character Recognition)**: Extract all visible text from images
- **UI Component Detection**: Identify buttons, inputs, text fields, images, cards, etc.
- **Typography Analysis**: Detect fonts, sizes, weights, colors, hierarchy
- **Design Insights**: Analyze design style, color schemes, layout approaches, patterns
- **Automatic Tagging**: LLM-suggested tags based on content analysis (Implemented)

### **Fallback Strategy**
- If LLM analysis fails, falls back to basic pixel-based analysis
- Graceful degradation ensures app remains functional without API keys

## Next Priorities
1. **Testing Infrastructure** - Add proper test coverage
2. **Advanced Filtering** - Make tag/category filtering functional in UI
3. **UI/UX Improvements** - Drag & drop upload, bulk operations, image editing
5. **Performance Optimization** - Lazy loading, caching for large libraries

## Code Style & Conventions
**Linting Rules (analysis_options.yaml)**:
- Imports: Single quotes (`prefer_single_quotes`)
- Constructors: Use const (`prefer_const_constructors`)
- Finals: Prefer final fields (`prefer_final_fields`)
- Avoid print statements (`avoid_print`)
- Widget order: Child properties last (`sort_child_properties_last`)

**Theme System (IMPORTANT)**:
- ❌ NEVER hardcode colors: Use `AppTheme.of(context)` → semantic names (e.g., `colors.textPrimary`)
- ❌ NEVER use magic numbers for dimensions: Use `AppTheme.spacing*` or `AppTheme.radius*`
- ✅ Always use Typography helpers: `AppTheme.heading3(context)`, `AppTheme.bodyRegular(context)`
- ✅ Use AppShadows for elevation: `AppShadows.elevation2(context)`
- ✅ Frame: macOS-native UI (macos_ui), no Material Design

**Import Order**: dart: → package: → relative imports (single quotes)
