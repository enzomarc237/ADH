# Snapchat/Valdi Framework

**Repository:** https://github.com/Snapchat/Valdi  
**Status:** Beta (production-proven for 8 years at Snap)  
**License:** MIT

## Core Purpose
Cross-platform UI framework delivering native performance without sacrificing developer velocity. Compiles declarative TypeScript/TSX components directly to native views (iOS, Android, macOS) - no web views, no JavaScript bridges.

## Key Features
- Instant hot reload (millisecond-level changes)
- Full VSCode debugging with breakpoints, profiling, heap dumps
- Automatic view recycling with global pooling system
- Viewport-aware rendering (only visible views inflated)
- C++ layout engine with minimal marshalling overhead
- Independent component re-rendering without parent re-renders
- Flexbox layout system with automatic RTL support
- Worker threads for multi-threaded JavaScript execution
- Native animations and advanced gesture recognition
- Built-in testing framework

## Integration Options
- Embed Valdi components in existing native apps (UIKit/Android)
- Embed native views within Valdi layouts via custom-view
- Polyglot modules: Write code in C++, Swift, Kotlin, Objective-C with type-safe TypeScript bindings
- Automatic code generation: TypeScript interfaces compile to Kotlin, Objective-C, Swift bindings
- Native protobuf support for efficient data serialization

## Installation
```bash
npm install -g @snap/valdi
valdi dev_setup
valdi bootstrap
valdi install ios  # or android
```

**Prerequisites:** Xcode (macOS only)

## Example Component
```tsx
import { Component } from 'valdi_core/src/Component';

class HelloWorld extends Component {
  onRender() {
    const message = 'Hello World! 👻';
    <view backgroundColor='#FFFC00' padding={30}>
      <label color='black' value={message} />
    </view>;
  }
}
```

## Related Repositories
- Snapchat/Valdi_Widgets - Component library

## Community
Discord: https://discord.gg/uJyNEeYX2U
