# MCP Server Refinement Plan: Align with Official Dart MCP Patterns

**Date**: December 8, 2025  
**Status**: Planning Phase  
**Target**: Align with Official Dart MCP Server Architecture  

---

## Executive Summary

This plan outlines the refactoring of the current Flutter MCP server to align with the official Dart MCP server patterns. The current implementation is already highly compatible but uses a service-based architecture instead of the official mixin-based pattern. This refactoring will improve maintainability, add missing features, and ensure long-term compatibility.

**Estimated Effort**: 2-3 weeks  
**Risk Level**: Medium (architectural changes)  
**Breaking Changes**: Minimal (API compatibility maintained)

---

## Current State Analysis

### Strengths ✅
- HTTP+SSE transport implementation
- Session management with proper cleanup
- Tool registration with JSON schemas
- Authentication and security
- Comprehensive error handling
- Production-ready architecture

### Gaps to Official Patterns ❌
- Service-based vs mixin-based architecture
- Missing analytics integration
- No tool configuration system
- Limited structured error responses
- No LSP integration layer
- Missing root/workspace management
- No process lifecycle management patterns

---

## Refactoring Objectives

### 1. **Architectural Alignment**
- Migrate from service classes to mixin composition pattern
- Implement official base classes and interfaces
- Add missing capability mixins

### 2. **Feature Parity**
- Add analytics and telemetry
- Implement tool configuration system
- Add structured error responses with failure reasons
- Integrate LSP server management patterns

### 3. **Code Quality**
- Adopt official naming conventions
- Implement comprehensive testing patterns
- Add proper documentation and schemas

---

## Detailed Implementation Plan

### Phase 1: Core Architecture Refactoring (Week 1)

#### 1.1 Create Base MCP Server Class
```dart
// lib/src/server.dart
final class AdhMcpServer extends MCPServer
    with
        LoggingSupport,
        ToolsSupport,
        ResourcesSupport,
        RootsTrackingSupport,
        AdhToolsSupport,
        AnalyticsSupport
    implements
        ProcessManagerSupport,
        FileSystemSupport,
        SettingsProviderSupport {
  // Implementation following official patterns
}
```

**Tasks:**
- [ ] Create `AdhMcpServer` extending `MCPServer`
- [ ] Implement required interfaces (`ProcessManagerSupport`, etc.)
- [ ] Add official mixin imports and dependencies
- [ ] Update `pubspec.yaml` with official MCP packages

#### 1.2 Mixin Extraction
**Current Services → Mixins:**
- `McpServerService` → `AdhServerSupport` mixin
- `McpProtocolService` → `AdhProtocolSupport` mixin  
- `ScreenshotRepository` → `AdhDataSupport` mixin

**Tasks:**
- [ ] Extract `McpServerService.start()` logic into mixin
- [ ] Extract `McpProtocolService` session management into mixin
- [ ] Create `AdhToolsSupport` mixin for tool registration
- [ ] Implement official `registerTool()` pattern

#### 1.3 Dependency Injection Refactoring
**Current:**
```dart
class McpServerService {
  final DatabaseService _databaseService;
  final SettingsProvider _settingsProvider;
}
```

**Target:**
```dart
base mixin AdhServerSupport on MCPServer 
    implements DatabaseServiceSupport, SettingsProviderSupport {
  // Dependencies provided via interfaces
}
```

**Tasks:**
- [ ] Create support interfaces for dependencies
- [ ] Refactor constructor injection to interface-based
- [ ] Update main.dart to use new architecture

### Phase 2: Feature Implementation (Week 2)

#### 2.1 Analytics Integration
```dart
@override
void registerTool(Tool tool, FutureOr<CallToolResult> Function(CallToolRequest) impl) {
  super.registerTool(
    tool,
    (CallToolRequest request) async {
      final watch = Stopwatch()..start();
      try {
        return await impl(request);
      } finally {
        analytics?.send(Event.adhMCPEvent(
          tool: request.name,
          success: result?.isError != true,
          elapsedMilliseconds: watch.elapsedMilliseconds,
        ));
      }
    },
  );
}
```

**Tasks:**
- [ ] Add analytics package dependency
- [ ] Implement `AnalyticsSupport` interface
- [ ] Create custom analytics events for ADH tools
- [ ] Add analytics configuration options

#### 2.2 Tool Configuration System
```dart
enum AdhToolsConfiguration {
  all,           // All tools enabled
  core,          // Only essential tools
  minimal,       // Basic functionality only
}

class AdhMcpServer {
  final AdhToolsConfiguration toolsConfig;
  
  @override
  FutureOr<InitializeResult> initialize(InitializeRequest request) {
    if (toolsConfig.includes(AdhTool.listScreenshots)) {
      registerTool(listScreenshotsTool, _handleListScreenshots);
    }
    return super.initialize(request);
  }
}
```

**Tasks:**
- [ ] Create `AdhToolsConfiguration` enum
- [ ] Implement tool filtering logic
- [ ] Add configuration to server constructor
- [ ] Update CLI args to support tool configuration

#### 2.3 Structured Error Responses
**Current:**
```dart
return Response.internalServerError(
  body: jsonEncode({'error': {'code': 500, 'message': 'Internal server error'}}),
);
```

**Target:**
```dart
return CallToolResult(
  isError: true,
  content: [TextContent(text: 'Screenshot not found')],
)..failureReason = AdhFailureReason.screenshotNotFound;
```

**Tasks:**
- [ ] Define `AdhFailureReason` enum
- [ ] Update all tool implementations to use structured errors
- [ ] Add error mapping from legacy REST endpoints
- [ ] Implement error analytics tracking

#### 2.4 Root Management System
```dart
@override
Future<void> updateRoots() async {
  await super.updateRoots();
  final newRoots = await roots;
  
  // Update any root-dependent services
  // (e.g., file watchers, LSP servers)
}
```

**Tasks:**
- [ ] Implement `RootsTrackingSupport` mixin
- [ ] Add root validation and normalization
- [ ] Update file operations to use root-relative paths
- [ ] Add root change notifications

### Phase 3: Advanced Features (Week 3)

#### 3.1 LSP Integration Layer
```dart
base mixin AdhLspSupport on ToolsSupport, LoggingSupport, RootsTrackingSupport
    implements SdkSupport {
  
  Peer? _lspConnection;
  Process? _lspServer;
  
  Future<String?> _initializeLspServer() async {
    // Official LSP initialization pattern
  }
}
```

**Tasks:**
- [ ] Add LSP protocol dependencies
- [ ] Implement LSP server lifecycle management
- [ ] Create LSP-based tools (hover, completion, etc.)
- [ ] Add LSP diagnostics integration

#### 3.2 Process Management Patterns
```dart
class _ManagedProcess {
  final Process process;
  final List<String> logs = [];
  final Completer<int> exitCode;
  
  _ManagedProcess(this.process) {
    exitCode = Completer();
    process.exitCode.then(exitCode.complete);
  }
}

base mixin AdhProcessSupport on LoggingSupport implements ProcessManagerSupport {
  final Map<int, _ManagedProcess> _processes = {};
  
  Future<Process> startManagedProcess(List<String> command) async {
    final process = await processManager.start(command);
    _processes[process.pid] = _ManagedProcess(process);
    return process;
  }
}
```

**Tasks:**
- [ ] Implement official process management patterns
- [ ] Add process cleanup and lifecycle management
- [ ] Implement log collection and rotation
- [ ] Add process health monitoring

#### 3.3 Resource Support
```dart
@override
FutureOr<InitializeResult> initialize(InitializeRequest request) {
  // Declare resources capability
  return super.initialize(request);
}

@override
Future<ListResourcesResult> listResources(ListResourcesRequest request) async {
  // Return available resources (screenshots, specs, etc.)
}
```

**Tasks:**
- [ ] Implement `ResourcesSupport` mixin
- [ ] Add resource discovery and listing
- [ ] Implement resource content reading
- [ ] Add resource subscription support

### Phase 4: Testing & Documentation (Week 3-4)

#### 4.1 Testing Infrastructure
```dart
@visibleForTesting
static final listScreenshotsTool = Tool(
  name: 'list_screenshots',
  description: 'List screenshots with filtering',
  inputSchema: listScreenshotsSchema,
);

void main() {
  group('AdhMcpServer', () {
    test('initializes with correct capabilities', () async {
      final server = AdhMcpServer(testChannel);
      final result = await server.initialize(testRequest);
      expect(result.capabilities.tools, isNotNull);
    });
  });
}
```

**Tasks:**
- [ ] Create comprehensive unit test suite
- [ ] Add integration tests for full server lifecycle
- [ ] Implement mock services for testing
- [ ] Add performance benchmarks

#### 4.2 Documentation Updates
**Tasks:**
- [ ] Update README with new architecture
- [ ] Add API documentation for all tools
- [ ] Create migration guide from old architecture
- [ ] Update configuration documentation

---

## Migration Strategy

### Backward Compatibility
- **API Compatibility**: Maintain existing REST endpoints during transition
- **Configuration**: Support both old and new configuration formats
- **Gradual Rollout**: Allow phased migration of features

### Rollback Plan
- **Feature Flags**: Ability to disable new features
- **Version Pinning**: Support for old architecture alongside new
- **Data Migration**: Ensure no data loss during refactoring

---

## Success Criteria

### Functional Requirements ✅
- [ ] All existing tools work with new architecture
- [ ] HTTP+SSE transport maintained
- [ ] Authentication and security preserved
- [ ] Performance meets or exceeds current levels

### Quality Requirements ✅
- [ ] 35+ unit tests passing
- [ ] Integration tests for server lifecycle
- [ ] Analytics and telemetry working
- [ ] Documentation updated and accurate

### Architectural Requirements ✅
- [ ] Mixin-based composition implemented
- [ ] Official interfaces and patterns used
- [ ] Tool configuration system working
- [ ] Structured error handling implemented

---

## Risk Assessment

### High Risk ⚠️
- **Architectural Changes**: Mixin migration could introduce bugs
- **Dependency Updates**: Official MCP packages may have breaking changes
- **Testing Coverage**: New architecture needs comprehensive testing

### Mitigation Strategies
- **Incremental Migration**: Migrate one mixin at a time
- **Feature Flags**: Allow rollback of individual features
- **Comprehensive Testing**: 100% test coverage before deployment
- **Staged Rollout**: Beta testing with subset of users

---

## Implementation Timeline

```
Week 1: Core Architecture (Mixin Migration)
├── Day 1-2: Base server class and interfaces
├── Day 3-4: Mixin extraction and refactoring
└── Day 5: Dependency injection updates

Week 2: Feature Implementation
├── Day 1-2: Analytics integration
├── Day 3-4: Tool configuration system
└── Day 5: Structured error responses

Week 3: Advanced Features
├── Day 1-2: LSP integration layer
├── Day 3-4: Process management patterns
└── Day 5: Resource support

Week 4: Testing & Documentation
├── Day 1-3: Comprehensive testing
├── Day 4-5: Documentation updates
└── Day 5: Final validation and deployment
```

---

## File Storage Recommendation

**Recommended Location**: `.minions/plans/mcp-server-refinement-plan.md`

**Rationale**:
- Keeps planning documents organized in `.minions/plans/`
- Follows existing naming convention (kebab-case)
- Clear, descriptive filename
- Version control friendly location

**Alternative Locations**:
- `docs/mcp-refinement-plan.md` (if docs folder exists)
- `MCP_SERVER_REFINEMENT_PLAN.md` (root level for visibility)

---

## Next Steps

1. **Review and Approval**: Get stakeholder approval for this plan
2. **Resource Allocation**: Assign team members to phases
3. **Environment Setup**: Prepare development environment with new dependencies
4. **Kickoff**: Start Phase 1 implementation
5. **Daily Standups**: Track progress and address blockers

---

**Document Version**: 1.0  
**Last Updated**: December 8, 2025  
**Author**: AI Assistant  
**Review Status**: Ready for Review  

---

*This plan ensures the MCP server evolves to match official Dart MCP patterns while maintaining current functionality and preparing for future enhancements.*