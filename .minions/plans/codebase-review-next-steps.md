# Plan: Codebase Review and Next Steps

## Stakeholder requirements

Hi, review the current repo codebase & outlines next steps

## Current state analysis

**Summary**: Mature MVP with core features complete (CRUD, analysis, MCP server, modern grid). Flutter macOS app, SQLite backend, LLM integration (OpenAI/Gemini), performant (pagination/thumbnails/indexes). UI native (macos_ui), tests 35/35 unit passing.

**Key Components**:
1. Models: Screenshot, DesignSpecification (JSON serializable)
2. Providers: ScreenshotProvider (ChangeNotifier + pagination), Riverpod filters
3. Repo/Services: ScreenshotRepository, DatabaseService, LLMService, MCP
4. UI: MasonryGridView, multi-select, drag-drop, search/tags, detail specs
5. MCP: SSE endpoints, JSON-RPC tools (list_screenshots, metadata, specs)

**Strengths**:
- Pagination (50/page, infinite scroll)
- Thumbnails/caching
- Batch ops (delete/favorite)
- LLM fallback to pixel analysis
- Tests: models/filtering/batch

**Metrics** (from docs):
- 500+ screenshots smooth (60FPS, <200MB RAM)
- Queries indexed (10-100x faster)

### Identified Gaps/Assumptions/Design Considerations
1. **State Mgmt Mix**: ChangeNotifier + Riverpod - migrate fully Riverpod
2. **Category UI**: Data ready, sidebar chips stubbed
3. **Export**: Service ready, UI button missing
4. **Edit Metadata**: Detail screen stub ("future feature")
5. **Tests**: Unit good, widget/integration pending
6. **Undo/Redo**: Batch ops irreversible
7. **ML/OCR**: Placeholders ready for google_ml_kit/TFLite

**Assumptions**:
- Local-only (no cloud, privacy-focused)
- macOS primary (desktop_drop/tray_manager)

### Potential Impact Areas
1. `lib/screens/home_screen.dart` - Wire categories/export
2. `lib/screens/screenshot_detail_screen.dart` - Edit UI
3. `lib/providers/*` - Full Riverpod migration
4. `test/` - Widget/integration tests
5. `pubspec.yaml` - ML deps (future)

### Dependencies
- Flutter 3+, macos_ui, sqflite_ffi, shelf, json_rpc_2
- LLM: dart_openai, flutter_gemini

## Questions

### Potential Risks
1. **Riverpod Migration**: Break existing providers (low - gradual)
2. **Tests**: Widget setup complex (med - use integration_test/)
3. **Scale**: 10k+ items (low - indexes/pagination handle)



1. **(Question Category - Question Title)**
**Question**: [Specific question text]
**Context**: [Why this question is needed, what analysis led to it]
**Stakeholder response**: (Leave blank for stakeholder to fill)

### Potential Risks

## Action plan

1. **(Logical Area: [Area Name])**
* **Requirements Addressed**: [List requirements]
* **Key Design Decisions**: [List key decisions from stakeholder responses]

Tasks:
1.1. **Task Description**: [Clear description]
* **Files**: [Specific files to modify/create]
* **Specific Changes**: [Detailed changes needed]
* **Justification**: [Link to requirements/design decisions]
* **Dependencies**: [Other tasks that must complete first]
* **Complexity**: [Low/Medium/High]
* **Verification Criteria**: [How to verify task completion]

**Verification (Logical Area)**: [How to verify the entire logical area works correctly]

## Implementation Summary

## Testing Notes
