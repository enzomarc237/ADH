# AGENT.md - AI Design Inspiration Hub

## Build/Test Commands
- **Build**: `flutter build macos --release`
- **Run debug**: `flutter run -d macos`
- **Test all**: `flutter test`
- **Test single**: `flutter test test/models/screenshot_test.dart`
- **Code gen**: `flutter pub run build_runner build --delete-conflicting-outputs`
- **Analyze**: `flutter analyze`
- **Format**: `flutter format lib/`

## Architecture
- **Pattern**: Repository + Provider (state) + Service layers
- **Database**: SQLite via sqflite_common_ffi in `DatabaseService`
- **State**: Provider pattern (`ScreenshotProvider`, `SettingsProvider`)
- **Data flow**: UI → Provider → Repository → Database/FileStorage services
- **MCP integration**: HTTP server via shelf for AI agent communication

## Key Components
- **Models**: Screenshot, Category, Tag, DesignSpecification (JSON serializable with .g.dart files)
- **Services**: DatabaseService, FileStorageService, ImageAnalysisService, McpServerService, ExportService
- **Testing**: flutter_test framework with testWidgets/expect patterns

## Missing/Incomplete Features
- **Advanced Search**: Tag/category/date filtering (UI exists, logic basic)
- **UI/UX**: Drag & drop upload, bulk operations, grid controls, image editing
- **Testing**: Proper unit/widget tests (only placeholder smoke test exists)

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
- **Automatic Tagging**: LLM-suggested tags based on content analysis

### **Fallback Strategy**
- If LLM analysis fails, falls back to basic pixel-based analysis
- Graceful degradation ensures app remains functional without API keys

## Next Priorities
1. **Testing Infrastructure** - Add proper test coverage
2. **Advanced Filtering** - Make tag/category filtering functional in UI
3. **Auto-tagging** - Use LLM analysis results for automatic tagging
4. **UI/UX Improvements** - Drag & drop upload, bulk operations, image editing
5. **Performance Optimization** - Lazy loading, caching for large libraries

## Code Style (analysis_options.yaml)
- **Imports**: Single quotes preferred (`prefer_single_quotes`)
- **Constructors**: Use const where possible (`prefer_const_constructors`)
- **Finals**: Prefer final fields (`prefer_final_fields`)
- **Print**: Avoid print statements (`avoid_print`)
- **Widget order**: Child properties last (`sort_child_properties_last`)
- **Framework**: macOS-native UI via macos_ui package, not Material Design
