# ADH Design System

Modern, cohesive design system for the AI Design Inspiration Hub macOS desktop application. Implements contemporary macOS design principles with glassmorphic effects, advanced elevation system, and comprehensive component library.

## Table of Contents

- [Color System](#color-system)
- [Typography](#typography)
- [Spacing](#spacing)
- [Border Radius](#border-radius)
- [Shadows & Elevation](#shadows--elevation)
- [Blur Effects](#blur-effects)
- [Component Library](#component-library)
- [Interaction Patterns](#interaction-patterns)
- [Accessibility](#accessibility)

---

## Color System

### Light Theme Color Palette

#### Primary & Accent Colors
- **Primary Accent:** `#FF9500` (Warm Amber) - Main action color
- **Secondary Accent:** `#5B5BFF` (Blue-Purple) - Secondary actions

#### Background Layer System
- **Base Background:** `#FFFFFF` (Pure White) - Root layer
- **Card Layer 1:** `#FAFBFC` (Almost White) - Card/container backgrounds
- **Elevated Layer 2:** `#F5F5F7` (Light Gray) - Sidebar, secondary containers
- **Accented Layer:** `#EAEAEC` (Darker Gray) - Input fields, interactive areas
- **Hover Layer:** `#E8E8EB` (Medium Gray) - Hover states

#### Text Colors
- **Primary Text:** `#1D1D1F` (Almost Black) - Main content text
- **Secondary Text:** `#65656B` (Medium Gray) - Secondary content
- **Tertiary/Muted:** `#86868B` (Light Gray) - Tertiary content, labels
- **Disabled:** `#D2D2D7` (Very Light) - Disabled elements
- **Inverted:** `#F5F5F7` (Off-White) - Text on dark backgrounds

#### Semantic Colors
- **Success:** `#34C759` (iOS Green)
- **Warning:** `#FF9500` (iOS Orange)
- **Error:** `#FF3B30` (iOS Red)
- **Info:** `#00B0FF` (iOS Blue)
- **Neutral:** `#8E8E93` (iOS Gray)

### Dark Theme Color Palette

#### Background Layer System
- **Base Background:** `#000000` (Pure Black)
- **Card Layer 1:** `#1C1C1E` (Near-Black)
- **Elevated Layer 2:** `#2C2C2E` (Dark Gray)
- **Accented Layer:** `#3A3A3C` (Medium Gray)
- **Hover Layer:** `#424245` (Lighter Gray)

#### Text Colors
- **Primary Text:** `#F5F5F7` (Off-White)
- **Secondary Text:** `#A1A1A6` (Medium Gray)
- **Tertiary/Muted:** `#76767A` (Lighter Gray)
- **Disabled:** `#555559` (Dark Gray)
- **Inverted:** `#1D1D1F` (Almost Black)

#### Semantic Colors
- Same as light theme for consistency

### Usage Guidelines

Access colors through `AppTheme.of(context)`:

```dart
final colors = AppTheme.of(context);
Container(
  color: colors.baseBackground,
  child: Text(
    'Hello',
    style: TextStyle(color: colors.textPrimary),
  ),
)
```

**Never hardcode colors.** Always use the theme system for consistent light/dark mode support.

---

## Typography

### Font Stack
- **Primary Font:** `-apple-system, BlinkMacSystemFont, 'Segoe UI', 'San Francisco', sans-serif`
- **Monospace:** `'Monaco', 'Courier New', monospace`

### Typography Scale

| Style | Size | Weight | Letter Spacing | Line Height | Use Case |
|-------|------|--------|-----------------|-------------|----------|
| Display/Hero | 48px | 700 | -0.5px | 1.2 | Hero sections, banners |
| Heading 1 | 32px | 700 | -0.3px | 1.2 | Primary page title |
| Heading 2 | 24px | 600 | -0.2px | 1.2 | Section title |
| Heading 3 | 20px | 600 | 0px | 1.2 | Subsection title |
| Heading 4 | 16px | 600 | 0px | 1.2 | Card title |
| Body Large | 15px | 400 | 0.3px | 1.5 | Primary body text |
| Body Regular | 13px | 400 | 0.3px | 1.6 | Standard body text |
| Body Small | 12px | 400 | 0px | 1.5 | Secondary body text |
| Caption | 11px | 500 | 0px | 1.0 | Labels, badges, hints |
| Code/Mono | 13px | 400 | 0px | 1.5 | Code blocks, technical content |

### Usage Examples

```dart
// Headings
Text('Page Title', style: AppTheme.heading2(context));
Text('Section Title', style: AppTheme.heading3(context));

// Body text with custom colors
Text(
  'Description',
  style: AppTheme.bodyRegular(context, color: colors.textSecondary),
);

// Disabled text
Text('Disabled', style: AppTheme.disabled(AppTheme.bodyRegular(context)));

// Code
Text('function() { }', style: AppTheme.code(context));
```

---

## Spacing

| Token | Value |
|-------|-------|
| `spacingXs` | 4px |
| `spacingSm` | 8px |
| `spacingMd` | 12px |
| `spacingLg` | 16px |
| `spacingXl` | 24px |
| `spacingXxl` | 32px |
| `spacingXxxl` | 48px |

### Application Guidelines
- **Component padding:** 12-16px
- **Card spacing:** 16-24px internal, 16px external
- **Section separation:** 32px minimum
- **Page margins:** 24px sides

### Usage

```dart
Container(
  padding: EdgeInsets.all(AppTheme.spacingLg),
  margin: EdgeInsets.symmetric(vertical: AppTheme.spacingMd),
)
```

---

## Border Radius

| Token | Value | Use Case |
|-------|-------|----------|
| `radiusSmall` | 4px | Standard macOS controls |
| `radiusMedium` | 8px | Buttons, input fields |
| `radiusLarge` | 10px | Cards, containers |
| `radiusXL` | 16px | Modals, prominent containers |
| `radiusXXL` | 20px | Hero sections, large containers |

### Usage

```dart
BorderRadius.circular(AppTheme.radiusLarge)
// or
Container(
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
  ),
)
```

---

## Shadows & Elevation

### Elevation System

#### Elevation 0 (Baseline)
- No shadow
- Use for: Flat surfaces, backgrounds

#### Elevation 1 (Subtle)
- Light: `BoxShadow(color: gray @ 5%, blur: 4, offset: 0,1)`
- Dark: `BoxShadow(color: black @ 10%, blur: 4, offset: 0,1)`
- Use for: Hovered elements, subtle depth

#### Elevation 2 (Standard Cards)
- Light: `BoxShadow(color: gray @ 8%, blur: 12, offset: 0,4, spread: -1)`
- Dark: `BoxShadow(color: black @ 25%, blur: 12, offset: 0,4, spread: -1)`
- Use for: Cards, interactive elements

#### Elevation 3 (Modal/Dialog)
- Light: `BoxShadow(color: gray @ 12%, blur: 20, offset: 0,8)`
- Dark: `BoxShadow(color: black @ 35%, blur: 20, offset: 0,8)`
- Use for: Floating elements, modals

#### Elevation 4 (Prominent)
- Light: `BoxShadow(color: gray @ 15%, blur: 28, offset: 0,12)`
- Dark: `BoxShadow(color: black @ 45%, blur: 28, offset: 0,12)`
- Use for: Important overlays, important dialogs

### Usage

```dart
// Direct usage
container.boxShadow: AppShadows.elevation2(context),

// State-based shadows
boxShadow: AppShadows.forState(
  context,
  isHovered: true,
  isPressed: false,
)
```

---

## Blur Effects

### Glassmorphic Effects

#### Modal Blur (30 sigma)
- Heavy blur for modal backgrounds
- Creates frosted glass effect

#### Navigation Blur (12 sigma)
- Subtle blur for sidebar/header
- Maintains content visibility

#### Overlay Blur (25 sigma)
- Medium blur for overlays
- Balanced readability

#### Subtle Blur (8 sigma)
- Very light blur
- Minimal visual impact

### Usage

```dart
// Blur backdrop for modals
AppBlurs.getModalBlur(
  child: Container(color: Colors.black.withOpacity(0.3)),
)

// Custom blur
AppBlurs.customBlur(15, child: content)
```

---

## Component Library

### Buttons

#### AppButton
Primary, secondary, and tertiary button variants with full interaction states.

```dart
AppButton(
  label: 'Click Me',
  onPressed: () {},
  variant: AppButtonVariant.primary,
  icon: Icon(Icons.add),
  isLoading: false,
  isDisabled: false,
)
```

### Cards

#### AppCard
Modern card with elevation system, hover effects, and optional tapability.

```dart
AppCard(
  interactive: true,
  onTap: () {},
  elevation: 2,
  padding: EdgeInsets.all(16),
  child: Text('Card content'),
)
```

### Inputs

#### AppTextInput
Text input with focus state, error handling, and helper text.

```dart
AppTextInput(
  label: 'Email',
  placeholder: 'user@example.com',
  helperText: 'We\'ll never share your email',
  errorText: null,
  onChanged: (value) {},
)
```

#### AppToggle
Toggle switch for boolean values.

```dart
AppToggle(
  value: true,
  onChanged: (value) {},
  label: 'Enable notifications',
)
```

#### AppDropdown
Select dropdown with customizable items.

```dart
AppDropdown<String>(
  label: 'Choose option',
  value: selectedValue,
  items: [
    AppDropdownItem(label: 'Option 1', value: '1'),
    AppDropdownItem(label: 'Option 2', value: '2'),
  ],
  onChanged: (value) {},
)
```

### Modals & Dialogs

#### AppModal
Premium modal with glassmorphic backdrop.

```dart
AppModal.show(
  context,
  title: 'Confirm Action',
  child: Text('Are you sure?'),
  actions: [
    AppModalAction(label: 'Cancel'),
    AppModalAction(label: 'Confirm', isPrimary: true),
  ],
)
```

#### AppConfirmDialog
Confirmation dialog for destructive actions.

```dart
bool confirmed = await AppConfirmDialog.confirm(
  context,
  title: 'Delete Item?',
  description: 'This cannot be undone.',
  isDestructive: true,
)
```

### States

#### AppEmptyState
Empty state with guidance and actions.

```dart
AppEmptyState(
  icon: Icons.inbox,
  title: 'No Items',
  description: 'Create your first item to get started',
  actions: [
    AppEmptyStateAction(
      label: 'Create Item',
      onPressed: () {},
    ),
  ],
)
```

#### AppErrorState
Error state with recovery options.

```dart
AppErrorState(
  title: 'Loading Failed',
  description: 'Unable to load content',
  errorDetails: 'Connection timeout',
  onRetry: () {},
)
```

#### AppSkeletonLoader
Loading skeleton with shimmer animation.

```dart
AppSkeletonLoader(
  itemCount: 3,
  height: 100,
)
```

### Notifications

#### AppToast
Toast notifications for feedback.

```dart
AppToast.success(context, 'Item saved');
AppToast.error(context, 'Failed to save');
AppToast.warning(context, 'Please be careful');
AppToast.info(context, 'New update available');
```

### Badges

#### AppBadge
Label/tag badge.

```dart
AppBadge(
  label: 'New',
  backgroundColor: colors.success,
  icon: Icons.star,
)
```

#### AppStatusBadge
Semantic status badge.

```dart
AppStatusBadge(
  label: 'Completed',
  type: AppStatusBadgeType.success,
)
```

### Settings

#### AppSettingsSection
Collapsible settings section.

```dart
AppSettingsSection(
  title: 'General',
  collapsible: true,
  children: [
    AppSettingsField(
      label: 'Theme',
      description: 'Choose your preferred theme',
      content: AppDropdown(...),
    ),
  ],
)
```

### List & Grid Views

#### AppViewToggle
Toggle between grid and list views.

```dart
AppViewToggle(
  value: currentView,
  onChanged: (view) {},
)
```

#### AppListViewItem
List view item with thumbnail and details.

```dart
AppListViewItem(
  thumbnail: imageUrl,
  title: 'Item Title',
  subtitle: 'Category',
  description: 'Additional details',
  onTap: () {},
  selected: false,
)
```

### Context Menu

#### AppContextMenu
Right-click context menu.

```dart
AppContextMenu.show(
  context,
  position: tapDetails.globalPosition,
  items: [
    AppContextMenuItem(
      label: 'Copy',
      icon: Icons.copy,
      onTap: () {},
    ),
    AppContextMenuItem.divider(),
    AppContextMenuItem(
      label: 'Delete',
      icon: Icons.delete,
      isDestructive: true,
      onTap: () {},
    ),
  ],
)
```

---

## Interaction Patterns

### State Transitions

#### Hover State
- **Cards/Containers:** Elevation 1 shadow + 3% lighter background
- **Buttons:** Primary color at 90% opacity
- **Text:** No visible change, cursor changes

#### Pressed/Active State
- **Shadow:** Elevation 2
- **Scale:** 98% (subtle shrink)
- **Background:** 10% darker
- **Duration:** 100ms

#### Focused (Keyboard) State
- **Ring:** 2px solid primary color
- **Offset:** 4px
- **Opacity:** 60%

#### Disabled State
- **Opacity:** 50%
- **Cursor:** not-allowed
- **No interaction feedback**

#### Loading State
- **Opacity:** 70%
- **Show spinner/progress**
- **Disable interaction**

### Animation Timings

- **Micro-interactions** (opacity, color): 150ms `ease-out`
- **Scale/transform:** 200ms `cubic-bezier(0.4, 0, 0.2, 1)`
- **Large transitions** (modals): 300ms `ease-in-out`

### Visual Feedback

```dart
// Use AppInteractions for consistent timing
duration: AppInteractions.microInteractionDuration,
curve: AppInteractions.microInteractionCurve,

// Get interaction colors
hoverColor: AppInteractions.getHoverColor(baseColor),
pressedColor: AppInteractions.getPressedColor(baseColor),
```

---

## Accessibility

### Color Contrast

- **WCAG AA minimum:** 4.5:1 ratio for normal text
- **WCAG AAA preferred:** 7:1 ratio for normal text
- All colors tested and compliant with WCAG AA (AAA preferred)

### Touch Targets

- **Minimum size:** 44px × 44px on desktop
- Buttons, toggles, and interactive elements meet this standard

### Keyboard Navigation

- All interactive elements are keyboard accessible
- Tab order follows visual flow
- Escape key dismisses modals/overlays
- Arrow keys navigate lists and grids

### Screen Readers

- Semantic HTML structure maintained
- Proper labels and descriptions for inputs
- Icons include alt text/labels where needed
- Status messages communicated to assistive tech

### Visual Clarity

- Not relying solely on color to convey information
- Icons and text used together for clarity
- High contrast maintained in both themes
- Clear focus indicators

---

## Implementation Best Practices

### 1. Always Use Theme Colors

❌ **Avoid:**
```dart
Container(color: Color(0xFF1D1D1F))
```

✅ **Do:**
```dart
Container(color: AppTheme.of(context).textPrimary)
```

### 2. Consistent Spacing

❌ **Avoid:**
```dart
padding: EdgeInsets.all(13)
```

✅ **Do:**
```dart
padding: EdgeInsets.all(AppTheme.spacingMd)
```

### 3. Use Elevation System

❌ **Avoid:**
```dart
boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)]
```

✅ **Do:**
```dart
boxShadow: AppShadows.elevation2(context)
```

### 4. Apply Consistent Typography

❌ **Avoid:**
```dart
TextStyle(fontSize: 14, fontWeight: FontWeight.w600)
```

✅ **Do:**
```dart
AppTheme.heading4(context)
```

### 5. Enable Light/Dark Mode

✅ **All components automatically adapt to light/dark theme**

```dart
// Components automatically use correct colors
AppButton(label: 'Click', onPressed: () {})  // Works in both themes
```

---

## Version History

**v1.0.0** - Initial modern design system
- Comprehensive color system with semantic names
- Advanced elevation and shadow system
- Glassmorphic blur effects
- Complete component library
- Interaction patterns and feedback system
- Full light/dark theme support
- WCAG AA accessibility compliance

---

## Questions & Support

For questions about the design system or component usage, refer to:
- Component implementation in `/lib/widgets/`
- Theme configuration in `/lib/theme/`
- This documentation for guidelines and patterns
