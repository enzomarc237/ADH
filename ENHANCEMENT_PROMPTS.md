# AI Design Inspiration Hub - UI Enhancement Technical Prompts

**Project Context:**
- **Framework:** Flutter (macOS desktop app using macos_ui package)
- **Current Tech Stack:** Flutter 3.x, macos_ui ^2.0.0, Riverpod for state management
- **Current Theme:** AppTheme system with centralized color, spacing, and typography tokens
- **Architecture:** Modular widget structure with screens, widgets, services, and models
- **Current Color Palette:**
  - Primary: Orange (#FF6B35) with light (#FF8B5C) and dark (#E55A2B) variants
  - Light Theme: White cards, light gray backgrounds (#FAFAFA), neutral text
  - Dark Theme: Dark gray cards (#2C2C2C), darker backgrounds (#1E1E1E)
- **Status:** Functional but lacking modern polish, advanced visual refinement, and some UX patterns

---

## Enhancement Area 1: Visual Design & Theme Modernization

### Current State
- Basic functional color scheme (orange primary)
- Simple spacing and border radius tokens
- Flat design with minimal effects
- Limited typography hierarchy
- No micro-interactions or visual feedback patterns

### Enhancement Objectives
1. Modernize to match contemporary macOS design language (Sonoma/Ventura era)
2. Add sophisticated visual layers: shadows, blur effects, glassmorphic elements
3. Enhance typography hierarchy and readability
4. Introduce subtle animations and transitions
5. Improve visual feedback for interactive elements
6. Maintain dark mode support with refined colors

### Detailed Technical Specification

#### 1. **Modern Color Palette Expansion**
**Objective:** Replace the functional palette with a sophisticated, modern one that feels premium and macOS-native.

**Light Theme Color System:**
- **Primary/Accent Colors:**
  - Primary: Update from #FF6B35 to a refined accent (suggest: #FF9500 - warm amber, or #FF6B35 refined)
  - Accent Gradient: Primary to secondary (for visual richness)
  - Secondary Accent: #5B5BFF (blue-purple) for secondary actions
  
- **Background Layer System (crucial for depth):**
  - Base Background: #FFFFFF (pure white) - deepest layer
  - Card/Container Layer 1: #FAFBFC (almost white, 96% white)
  - Elevated Layer 2: #F5F5F7 (sidebar, secondary containers)
  - Accented Layer: #EAEAEC (input fields, tertiary containers)
  - Hover Layer: #E8E8EB (interactive hover states)

- **Text Color System (contrast-optimized):**
  - Primary Text: #1D1D1F (almost black, not pure black for reduced eye strain)
  - Secondary Text: #65656B (medium gray, 40% opacity on backgrounds)
  - Tertiary/Muted: #86868B (lighter gray, 55% opacity)
  - Disabled/Ghost: #D2D2D7 (very light gray)
  - Inverted (on dark backgrounds): #F5F5F7

- **Dark Theme Color System:**
  - Base Background: #000000 (pure black)
  - Card Layer 1: #1C1C1E (near-black cards)
  - Elevated Layer 2: #2C2C2E (sidebar, elevated containers)
  - Accented Layer: #3A3A3C (input fields, interactive areas)
  - Hover Layer: #424245 (subtle contrast for hovers)
  - Text: #F5F5F7 (off-white primary)
  - Secondary: #A1A1A6 (medium gray)
  - Tertiary: #76767A (lighter gray)

- **Status & Semantic Colors (both themes):**
  - Success: #34C759 (iOS-native green)
  - Warning: #FF9500 (iOS-native orange)
  - Error: #FF3B30 (iOS-native red)
  - Info: #00B0FF (iOS-native blue)
  - Neutral: #8E8E93 (iOS-native gray)

**Implementation Requirements:**
- Extend `AppColorsLight` and `AppColorsDark` classes with new colors
- Use semantic color names (not color names like "textPrimary")
- Add gradient definitions for accent layers
- Define semi-transparent overlays for elevation effects
- Create color variants for disabled/inactive states

**Success Criteria:**
- All colors are accessible (WCAG AA minimum, AAA preferred)
- Dark theme shows natural contrast without being harsh
- Light theme feels airy and premium
- Color system is comprehensive enough to eliminate hardcoded colors in widgets

---

#### 2. **Advanced Elevation & Shadow System**
**Objective:** Move from flat design to a layered, dimensional design using macOS-style shadows and blur.

**Shadow System (replace simple cardShadow):**
- **Elevation 0 (Baseline):** No shadow, flat surface
- **Elevation 1 (Subtle):** Soft shadow for hovered elements
  - Light: `BoxShadow(color: gray.withOpacity(0.05), blurRadius: 4, offset: Offset(0, 1))`
  - Dark: `BoxShadow(color: black.withOpacity(0.1), blurRadius: 4, offset: Offset(0, 1))`
  
- **Elevation 2 (Standard Cards):** Used for most interactive elements
  - Light: `BoxShadow(color: gray.withOpacity(0.08), blurRadius: 12, offset: Offset(0, 4), spreadRadius: -1)`
  - Dark: `BoxShadow(color: black.withOpacity(0.25), blurRadius: 12, offset: Offset(0, 4), spreadRadius: -1)`
  
- **Elevation 3 (Modal/Dialog):** For floating elements
  - Light: `BoxShadow(color: gray.withOpacity(0.12), blurRadius: 20, offset: Offset(0, 8), spreadRadius: 0)`
  - Dark: `BoxShadow(color: black.withOpacity(0.35), blurRadius: 20, offset: Offset(0, 8), spreadRadius: 0)`
  
- **Elevation 4 (Prominent):** For important overlays
  - Light: `BoxShadow(color: gray.withOpacity(0.15), blurRadius: 28, offset: Offset(0, 12), spreadRadius: 0)`
  - Dark: `BoxShadow(color: black.withOpacity(0.45), blurRadius: 28, offset: Offset(0, 12), spreadRadius: 0)`

**Blur Effects (using BackdropFilter or MacosTheme):**
- Background blur for modals/overlays: 20-40 sigma
- Navigation blur: 10-15 sigma for sidebar/header
- Implement using `BackdropFilter` with `ImageFilter.blur()` from `dart:ui`

**Implementation:**
- Create `AppShadows` class with static methods:
  ```dart
  static BoxShadow elevation1(BuildContext context) { ... }
  static BoxShadow elevation2(BuildContext context) { ... }
  // etc.
  ```
- Create `AppBlurs` class for backdrop filters
- Update all existing `cardShadow()` calls to use new elevation system
- Apply shadows based on component interaction state (hover, active, focus)

---

#### 3. **Border Radius & Geometry Refinement**
**Objective:** Define a modern radius system that works well at macOS scales.

**Current vs. Proposed:**
- Small: Keep 4px (standard macOS control corner)
- Medium: Keep 8px (standard for cards, buttons)
- Large: Update from 12px to 10px (more macOS-native)
- **New XL:** 16px (for prominent containers, modals)
- **New XXL:** 20px (for hero sections, full-width containers)

**Application Guidelines:**
- Buttons: 8px (medium)
- Card containers: 10px (large)
- Image corners: 10px (large)
- Modal/Dialog: 16px (XL) for premium feel
- Input fields: 8px (medium)
- Badges/pills: 16px (XL) for rounded appearance

---

#### 4. **Typography Hierarchy Enhancement**
**Objective:** Define a robust, modular typography scale with better readability.

**Font Stack:** (Use system fonts for macOS native feel)
- Primary: `-apple-system, BlinkMacSystemFont, 'Segoe UI', 'San Francisco', sans-serif`
- Monospace: `'Monaco', 'Courier New', monospace` (for code/technical content)

**Typography Scale (8px baseline):**
- **Display/Hero:** 48px, 700 weight, -0.5px letter-spacing (new)
- **Heading 1:** 32px, 700 weight, -0.3px letter-spacing (new)
- **Heading 2:** 24px, 600 weight, -0.2px letter-spacing (was headingLarge)
- **Heading 3:** 20px, 600 weight, 0px letter-spacing (was headingMedium)
- **Heading 4:** 16px, 600 weight, 0px letter-spacing (was headingSmall)
- **Body Large:** 15px, 400 weight, 0.3px line-height: 1.5 (refined)
- **Body Regular:** 13px, 400 weight, 0.3px line-height: 1.6 (was bodyMedium)
- **Body Small:** 12px, 400 weight, 0px line-height: 1.5 (was bodySmall)
- **Caption:** 11px, 500 weight, 0px (new - for labels, badges)
- **Code/Mono:** 13px, 400 weight, monospace

**Line Height Strategy:**
- Headings: 1.2x (tight)
- Body: 1.5-1.6x (readable)
- Dense layouts: 1.4x

**Implementation:**
- Add new text style methods to `AppTheme`
- Include color parameters in text styles (no hardcoding)
- Define variants: `.regular`, `.semibold`, `.bold` for each size
- Add `.disabled` variant that auto-applies reduced opacity

---

#### 5. **Spacing System Modernization**
**Objective:** Ensure spacing creates breathing room in modern, less-cramped layouts.

**Current vs. Proposed:**
- XS: Keep 4px (gutters, minor spacing)
- SM: Keep 8px (component padding, small gaps)
- MD: Keep 12px (standard padding, moderate gaps)
- LG: Keep 16px (component spacing, container padding)
- XL: Keep 24px (section spacing)
- **New XXL:** 32px (major section separation)
- **New XXXL:** 48px (page-level sections, breathing room)

**Application Guidelines:**
- Component internal padding: 12-16px
- Card spacing: 16px-24px internal, 16px external
- Section separation: 32px minimum
- Page margins: 24px sides (macOS standard)
- Input field padding: 10px horizontal, 8px vertical

---

#### 6. **Interactive State & Feedback System**
**Objective:** Define consistent interaction feedback across all interactive elements.

**Interaction States (for all interactive components):**
- **Normal/Default:** Base colors, no effect
- **Hover:** 
  - Cards/Containers: Apply `elevation1` shadow + slight background lightening (3% lighter)
  - Buttons: Apply primary color with 90% opacity
  - Text: No visible change, but cursor changes
  
- **Pressed/Active:**
  - Apply `elevation2` shadow
  - Scale: 98% (subtle shrink)
  - Background: 10% darker
  - Duration: 100ms
  
- **Focused (Keyboard):**
  - Outer ring: 2px solid primary color
  - Offset: 4px
  - Color: Primary with 60% opacity
  
- **Disabled:**
  - Opacity: 50%
  - No interaction feedback
  - Cursor: not-allowed
  
- **Loading:**
  - Opacity: 70%
  - Show spinner/progress indicator
  - Disable interaction

**Transition Speeds:**
- Micro-interactions (opacity, color): 150ms ease-out
- Scale/transform: 200ms cubic-bezier(0.4, 0, 0.2, 1)
- Large transitions (modals): 300ms ease-in-out

**Visual Feedback Implementation:**
- Ripple effect for tap feedback (iOS-style)
- Color transition for hover states
- Shadow elevation on interaction
- Scale transformation on press
- Use `MouseRegion`, `GestureDetector` to detect interactions

---

#### 7. **Glassmorphic Elements (for Modals & Overlays)**
**Objective:** Use frosted glass effect for premium, modern feel.

**Implementation:**
- Modal backdrop: `BackdropFilter(filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20))`
- Overlay color: Primary color (10% opacity) + blur for frosted glass effect
- Container background: Color with 85-90% opacity + blur
- Border: 1px solid with 30% opacity white/black (depending on theme)

**Use Cases:**
- Search overlays
- Quick action panels
- Settings sub-panels
- Floating action menus

---

### Implementation Checklist for Enhancement Area 1

- [ ] Update `AppTheme.dart` with complete color system
- [ ] Create `AppShadows` class with elevation methods
- [ ] Create `AppBlurs` class for backdrop effects
- [ ] Add typography helpers to `AppTheme`
- [ ] Define all spacing tokens
- [ ] Create interactive state definitions document
- [ ] Implement glassmorphic modal system
- [ ] Audit all existing widgets for hardcoded colors (use Grep)
- [ ] Update all widgets to use new color/spacing/shadow tokens
- [ ] Add transition curves to all interactive elements
- [ ] Test in both light and dark themes
- [ ] Verify accessibility contrast ratios
- [ ] Create visual documentation/screenshot references

---

## Enhancement Area 2: Navigation & Sidebar

### Current State
- Basic macOS sidebar with categories and tags
- Simple text labels for navigation items
- Standard icons (CupertinoIcons)
- No visual distinction for active state
- Limited discoverability of features
- Header clutter in sidebar

### Enhancement Objectives
1. Modern sidebar layout with refined visual hierarchy
2. Enhanced active state indicators with smooth transitions
3. Improved icon design and custom icons
4. Better organization of navigation sections
5. Add quick actions and toolbar
6. Responsive sidebar behavior

### Detailed Technical Specification

#### 1. **Sidebar Layout Restructuring**
**Structure:**
```
┌─────────────────────────────────┐
│ [APP LOGO]  AI Design Hub   [+] │  <- Header (60px)
├─────────────────────────────────┤
│ 🔍 Search...                    │  <- Search bar (48px, elevated)
├─────────────────────────────────┤
│ 📷 All Screenshots              │  <- Primary nav item (44px)
│ ♡ Favorites (3)                 │
│ 🎨 Suggested Designs            │  <- New: AI suggestions
├─────────────────────────────────┤
│ CATEGORIES                      │  <- Section header
│ ├─ UI Components                │
│ ├─ Dashboards                   │
│ └─ Mobile Apps                  │
├─────────────────────────────────┤
│ TAGS                            │  <- Section header
│ ├─ Minimalist (5)               │
│ ├─ Glassmorphism (2)            │
│ └─ Dark Mode (8)                │
├─────────────────────────────────┤
│                                 │  <- Spacer (flex)
├─────────────────────────────────┤
│ ⚙️ Settings                      │  <- Footer actions
│ 📁 Open Library                  │
└─────────────────────────────────┘
```

**Dimensions:**
- Sidebar width: 260px (fixed, macOS standard)
- Item height: 44px (macOS touch target minimum)
- Section header: 40px with 12px top margin
- Icon size: 20px
- Text size: 13px (body regular)

**Interaction Behavior:**
- Items have 12px horizontal margins (48px total width)
- Active indicator: 4px left border accent + background highlight
- Hover: Background color highlight (2% lighter in light theme)
- Transition time: 150ms for all state changes

#### 2. **Active State Indicator System**
**Current:** Simple selection highlight
**Enhanced:** Multi-layered visual feedback

**Implementation:**
- **Left Border Accent:** 4px solid primary color (#FF9500), placed at item left
- **Background Fill:** Semi-transparent primary (8% opacity) covers full item
- **Smooth Transition:** Animate both color and opacity over 150ms
- **Focus Ring:** Optional keyboard focus ring (2px primary color, offset 2px)

**Code Pattern:**
```dart
AnimatedContainer(
  duration: Duration(milliseconds: 150),
  curve: Curves.easeOut,
  decoration: BoxDecoration(
    color: isActive 
      ? AppTheme.of(context).primaryColor.withValues(alpha: 0.08)
      : Colors.transparent,
    border: Border(
      left: BorderSide(
        color: isActive 
          ? AppTheme.of(context).primaryColor 
          : Colors.transparent,
        width: 4,
      ),
    ),
    borderRadius: BorderRadius.circular(8),
  ),
)
```

#### 3. **Icon System Enhancement**
**Current:** Standard CupertinoIcons
**Enhanced:** Custom, refined icon set

**Requirements:**
- Create custom icon set or use SF Symbols (native macOS)
- Size: 20x20px standard, 24x24px for emphasis
- Weight: Regular (400) for standard items, Semibold (600) for active
- Color: Inherit from text color, match theme automatically
- Spacing from label: 12px (horizontal gap)

**Icon Mapping:**
- All Screenshots: `square.grid.2x2` (SF Symbol)
- Favorites: `heart.fill` (SF Symbol)
- Suggested: `sparkles` (SF Symbol)
- Categories: `folder` (SF Symbol)
- Tags: `tag` (SF Symbol)
- Settings: `gear` (SF Symbol)
- Add: `plus.circle.fill` (SF Symbol)

**Implementation:** Create `AppIcons` class with SF Symbol references or custom SVGs in `assets/icons/`

#### 4. **Search Bar Enhancement**
**Current Position:** Within sidebar or main area
**Enhanced:** Elevated, prominent search in sidebar header

**Specifications:**
- Location: Top of sidebar, below app header
- Dimensions: 48px height, 12px horizontal margins (236px content width)
- Background: Background layer color with 1px border
- Placeholder text: "Search designs, tags..."
- Icon: Search glass (20px, left-aligned with 12px padding)
- Clear button: Visible when text entered (right-aligned)
- Behavior:
  - Single line input
  - Focus border: Primary color 2px
  - Rounded: 8px (medium)

**Search Scope:**
- Screenshots by title
- Categories
- Tags
- Design patterns (AI insights)

#### 5. **Section Headers & Grouping**
**Current:** Simple text with underline
**Enhanced:** Modern section headers with collapsibility

**Header Design:**
- Typography: 11px, 600 weight, all-caps, secondary text color
- Spacing: 16px top margin, 12px bottom margin
- Background: Optional subtle background (layer 2 color, 30% opacity)
- Left padding: 12px (aligns with items)
- Collapsible: Toggle arrow (rotate 90° on expand)
- Behavior: Click to expand/collapse section, state persists in local storage

**Section Metrics:**
- Show count badges: "TAGS (8)" format
- Highlight if section has unread/suggested items

#### 6. **Badges & Indicators**
**Objective:** Display counts, status, and suggestions

**Badge Styles:**
- **Count Badge:** Small circular/rounded indicator on right side
  - Size: 20px diameter
  - Background: Primary color, 30% opacity
  - Text: 10px, bold, center-aligned
  - Position: 12px from right edge
  
- **Indicator Dot:** Status indicator (3px diameter)
  - Position: Above/inside icon
  - Colors: Primary (active), gray (inactive), green (new)
  - Animation: Subtle pulse for new items

**Use Cases:**
- "Favorites (3)" - count badge
- "Suggested Designs" - dot indicator for has-suggestions
- "New Screenshots" - highlight color for recent additions

#### 7. **Responsive Sidebar Behavior**
**Objective:** Handle different window sizes gracefully

**Breakpoints:**
- **Collapsed (< 900px width):** Sidebar icons only, tooltip labels on hover
  - Width: 60px
  - Icons: 24px
  - Tooltips: Appear on hover, positioned right of sidebar
  
- **Compact (900-1200px):** Standard sidebar with abbreviated text
  - Width: 200px
  - Text labels abbreviated when possible
  
- **Full (> 1200px):** Complete sidebar with all information
  - Width: 260px
  - Full text labels, counts, descriptions

**Animation:** Smooth width transition (300ms) when toggling between states

#### 8. **Footer & Quick Actions**
**Location:** Bottom of sidebar, above system area

**Components:**
- Settings button (⚙️)
- Open Library button (📁) - opens file explorer
- Status indicator: "MCP Server: Connected" / "Disconnected"
  - Colored dot (green/red)
  - Click to show status details

**Spacing:** 16px top padding, 12px margins

---

### Implementation Checklist for Enhancement Area 2

- [ ] Redesign sidebar structure in `home_screen.dart`
- [ ] Create `SidebarItem` widget with enhanced styling
- [ ] Implement active state indicator with animation
- [ ] Create custom icon system (SF Symbols wrapper or custom icons)
- [ ] Add search bar to sidebar header
- [ ] Implement section headers with collapse/expand
- [ ] Add badge system for counts and indicators
- [ ] Implement responsive sidebar behavior
- [ ] Create footer with status indicator
- [ ] Add sidebar preferences (collapse state) to settings
- [ ] Implement smooth transitions for all state changes
- [ ] Test keyboard navigation (Tab, arrow keys)
- [ ] Verify accessibility (touch targets, contrast, labels)

---

## Enhancement Area 3: Screenshot Grid & List View

### Current State
- Basic grid layout (staggered or regular)
- Simple card-based item display
- Minimal hover effects
- Basic loading and empty states
- Limited visual feedback

### Enhancement Objectives
1. Modern grid design with refined card styles
2. Smooth hover and selection animations
3. Enhanced loading states with skeleton screens
4. Improved empty/error states with guidance
5. Add list view option with side-by-side comparison
6. Context menu and quick actions

### Detailed Technical Specification

#### 1. **Grid Layout Modernization**
**Current:** `flutter_staggered_grid_view`
**Enhanced:** Refined grid with dynamic columns

**Grid Configuration:**
- **Light Mode:** 3-4 columns depending on window width
- **Dark Mode:** Same column count
- Item spacing (gap): 16px (both horizontal and vertical)
- Outer margins: 24px (left/right), 16px (top/bottom)

**Responsive Columns:**
- 1200-1400px: 3 columns (optimal for detailed preview)
- 1400-1600px: 4 columns (more density)
- 1600px+: 4-5 columns (high-res displays)
- <1200px: 2 columns (compact)

**Aspect Ratio:**
- Cards: 16:10 aspect ratio (or preserve original, max 16:10)
- Image inside: Maintain original aspect ratio, centered, cropped/contained

#### 2. **Card Design System**
**Card Specifications:**
- Background: Layer 1 (white in light, #1C1C1E in dark)
- Border: 1px subtle border (borderLight color)
- Border Radius: 10px (large)
- Padding: 0 (image bleeds to edges)
- Shadow: `elevation2` by default

**Card Anatomy:**
```
┌────────────────────────────┐
│ [IMAGE - full bleed]       │  <- 3/4 of card height
├────────────────────────────┤
│ Title (max 2 lines)        │  <- 10px top padding
│ Category • Tags            │  <- Secondary text
└────────────────────────────┘
     <Overlay content on hover>
```

**Card Internal Spacing:**
- Image section: 12px padding all sides (within card)
- Text section: 12px padding left/right, 10px top, 12px bottom
- Title text: 14px, 600 weight
- Metadata: 12px, secondary text color

#### 3. **Hover State Enhancement**
**Objective:** Rich, layered hover feedback

**Hover Effects (compound animation):**
1. **Shadow Elevation:** `elevation2` → `elevation3` (smooth transition)
2. **Scale Transform:** 100% → 102% (slight growth for emphasis)
3. **Background Shift:** Subtle color change on metadata section
4. **Overlay Appearance:** Action buttons appear (fade in 150ms)
5. **Image Brightness:** Slight brighten effect (+5% brightness)

**Overlay Components (visible on hover):**
- **Toolbar (top-right):** 
  - Quick view icon (32x32px button)
  - Favorite toggle (heart icon)
  - More menu (ellipsis)
  - Background: Semi-transparent dark backdrop (60% opacity)
  - Border radius: 8px
  - Spacing: 8px internal

- **Bottom Actions (on hover):**
  - Background: Gradient fade (transparent at top to dark at bottom)
  - Height: 60px
  - Actions: "View Details" button (primary), "Export" button (secondary)
  - Text: 13px, white on dark background

**Timing:**
- Hover enter: 100ms fade-in for overlay
- Hover exit: 200ms fade-out for overlay
- Scale: 300ms cubic-bezier for smooth growth

#### 4. **Selection & Multi-Select UI**
**Current:** Simple checkbox or highlight
**Enhanced:** Modern selection with visual feedback

**Selection Indicators:**
- **Selected State:**
  - Checkbox appears (top-left, 24x24px)
  - Background highlight: Primary color, 12% opacity
  - Border: 2px solid primary color
  - Transition: 150ms ease-out
  
- **Unselected State:**
  - Checkbox hidden (or semi-transparent outline)
  - Normal background
  - Normal border

**Batch Selection:**
- Cmd+A: Select all visible
- Shift+Click: Range select
- Ctrl/Cmd+Click: Toggle single
- Show count: "X of Y selected" in toolbar (if items selected)

**Selection Toolbar:**
- Position: Floating above grid or fixed bottom toolbar
- Actions: Delete, Export, Add to Folder, Copy Link, etc.
- Animation: Slide up from bottom with 200ms ease

#### 5. **Loading State Enhancement**
**Current:** Generic spinner
**Enhanced:** Skeleton screens with pulse animation

**Skeleton Screen Design:**
- Grid of placeholder cards (same dimensions as real cards)
- Placeholder image: Gradient shimmer (light gray → white → light gray)
- Placeholder title: 2 gray bars (pulse animation)
- Placeholder metadata: 1 gray bar (shorter, pulse animation)
- Pulse animation: 1.5s duration, infinite, ease-in-out

**Implementation:**
- Use `shimmer` effect with gradient
- Animate with `AnimationController` looping
- Duration: 1.5s per shimmer
- Color: Base color (background) with 5% white overlay moving left-to-right

**Loading Progress:**
- Show "Loading: 5 of 15" text at bottom
- Progress bar: Linear, full-width, subtle
- Color: Primary color

#### 6. **Empty State Design**
**Current:** Generic "No screenshots" text
**Enhanced:** Onboarding-style empty state with guidance

**Empty State Structure:**
```
    [Large Icon - 64x64px] (primary color, 40% opacity)
         "No Screenshots Yet"    (heading 3, centered)
    "Start your inspiration library by    (body regular, secondary)
     importing screenshots or browsing"
         [Import Button] [Browse]         (primary + secondary buttons)
         [Learn More] link                (text link, info color)
```

**Dimensions:**
- Container: Centered, max-width 400px
- Icon: 64px, primary color at 40% opacity
- Title: 18px, 600 weight
- Description: 14px, secondary text, 1.5 line height
- Spacing: 16px between elements
- Button group: 12px spacing, 44px height

**Content Variations:**
- Empty library: Show import/browse actions
- Empty search results: Show "No results" + clear filters button
- Empty favorites: Show "Favorite designs to see them here" + browse button
- Loading error: Show error icon (red) + retry button + support link

#### 7. **Error State Presentation**
**Objective:** Helpful error states with recovery options

**Error State Design:**
```
  [Error Icon - 64x64px] (red/error color, 40% opacity)
        "Something Went Wrong"    (heading 3)
   "Unable to load screenshots.    (body small, secondary)
    Check your connection and try"
         [Retry] [Export Log]     (primary + tertiary buttons)
  Error Details (expandable):       (code/mono text, gray background)
  "Connection timeout at 12:34 PM"
```

**Error Types & Messages:**
- Network error: "Connection failed. Check your internet."
- Database error: "Unable to access library. Restart the app."
- File error: "Screenshot file not found or corrupted."
- Permission error: "Permission denied to access file."
- MCP error: "AI service unavailable. Check MCP server."

**Recovery Actions:**
- Retry button (primary action)
- View error log (details expander)
- Contact support link (if persistent error)
- Export error report (for debugging)

#### 8. **List View Option**
**Objective:** Alternative view for detailed comparison

**List View Layout:**
- Thumbnail (120px height on left): Image preview
- Details (right side):
  - Title (13px, 600 weight)
  - Category + Tags (12px, secondary)
  - AI Insights preview (13px, body, max 2 lines)
  - Status indicators (AI analyzed, saved, etc.)
  - Date added (12px, muted)
- Height per row: 120px
- Spacing: 12px between rows
- Divider: 1px borderLight

**View Toggle:**
- Position: Top-right of content area
- Icons: Grid and List icons
- Style: Button group, toggle between views
- Persistence: Save user preference to settings

#### 9. **Context Menu**
**Objective:** Right-click quick actions

**Menu Items:**
- Quick View
- Favorite / Unfavorite
- Copy Link
- Export as PNG / PDF
- Add to Folder
- Edit Tags
- Delete
- Show File in Finder

**Styling:**
- macOS-native context menu
- Icons for each action (optional, subtle)
- Separators between related groups
- Keyboard shortcuts shown (Cmd+C, etc.)

---

### Implementation Checklist for Enhancement Area 3

- [ ] Refactor grid layout with responsive columns
- [ ] Redesign grid cards with new AppTheme tokens
- [ ] Implement comprehensive hover state system
- [ ] Add overlay toolbar with quick actions
- [ ] Implement selection UI with multi-select support
- [ ] Create skeleton screen loading state
- [ ] Design and implement enhanced empty states
- [ ] Design and implement enhanced error states
- [ ] Add list view toggle with persistence
- [ ] Implement right-click context menu
- [ ] Add smooth transitions for all state changes
- [ ] Test responsiveness at various window sizes
- [ ] Optimize image rendering (cached_network_image improvements)
- [ ] Verify accessibility (focus, keyboard nav, screen readers)

---

## Enhancement Area 4: Detail & Analysis Screen

### Current State
- Basic detail view with image and metadata
- Simple list of AI insights
- Minimal visual organization
- Basic color palette display
- No visual analysis presentation

### Enhancement Objectives
1. Modern detail layout with visual hierarchy
2. Rich presentation of AI analysis results
3. Enhanced color palette display with interactions
4. Design pattern visualization
5. Related screenshots/recommendations panel
6. Improved readability and scannability

### Detailed Technical Specification

#### 1. **Detail Screen Layout Architecture**
**Structure (3-column layout on wide screens):**
```
┌──────────────────────────────────────────────────────┐
│ [Back] [Export] [Favorite] [Settings]                │  <- Header (48px)
├──────────────────────────────────────────────────────┤
│                                                      │
│ ┌─ Image Panel ─────┬─ Metadata & Analysis ─────┬─ │
│ │                   │                            │ │  <- Left: 40%
│ │  [Large Image]    │ • Title                    │ │  <- Right: 60% split
│ │  (max 2:1 ratio)  │ • Category, Tags           │ │
│ │                   │ • Created, Modified        │ │
│ │                   │ • File size                │ │  <- Analysis: 50% right
│ │ [Save to...]      │ ┌──────────────────────┐  │ │
│ │                   │ │ AI INSIGHTS           │  │ │
│ │                   │ │ Design Style          │  │ │
│ │                   │ │ Color Analysis        │  │ │
│ │                   │ │ Typography            │  │ │
│ │                   │ │ Layout Patterns       │  │ │
│ │                   │ │ Accessibility         │  │ │
│ │                   │ └──────────────────────┘  │ │
│ └───────────────────┴────────────────────────────┘ │
│ ┌─ Related Designs (Recommendations Panel) ────────┐│
│ │ Similar Designs (horizontal scroll)             ││
│ │ [Design 1] [Design 2] [Design 3] [Design 4] ... ││
│ └─────────────────────────────────────────────────┘│
└──────────────────────────────────────────────────────┘
```

**Responsive Behavior:**
- **Wide (>1400px):** 3-column layout as above
- **Medium (1000-1400px):** 2-column (image + metadata stacked vertically)
- **Narrow (<1000px):** Single column (full-width image, then metadata)

#### 2. **Image Viewer Enhancement**
**Objective:** Premium image presentation with zoom/pan

**Implementation:**
- Full viewport image (max scale 2:1 aspect ratio)
- Background: Dark semi-transparent (80% opacity) with blur
- Image container: White/light card with corner radius (10px)
- Fit: `BoxFit.contain` with padding
- Zoom on hover: Optional "Inspect" button → opens fullscreen zoom view
- Zoom controls:
  - Scroll wheel: Zoom in/out
  - Double-click: Fit to screen
  - Buttons: Zoom in/out (+/-), Fit to screen icon
  - Pan: Click and drag when zoomed

**Fullscreen Mode:**
- Background: Pure black, 100% opacity
- Controls: Top-right corner floating toolbar
- Toolbar: Close button, zoom controls, export button
- On ESC: Return to normal view

**Image Loading:**
- Placeholder: Skeleton shimmer (matching image dimensions)
- Transition: Fade-in animation (200ms) when loaded
- Error state: Error icon + retry button

#### 3. **Metadata & File Info Panel**
**Location:** Top-right of image (in 3-column layout)

**Information Sections:**

**Section 1: Basic Info (24px spacing)**
- Title input field (editable on hover/focus)
  - Style: 18px, 600 weight, expandable height
  - Background: Transparent on normal, subtle background on focus
  - Border: 2px primary on focus, transparent otherwise
  
- Category dropdown (read-only or editable)
  - Style: 13px, body regular
  - Background: Layer 2 color
  - Border: 1px borderLight
  - Padding: 8px horizontal, 6px vertical
  - Disabled appearance: 50% opacity

**Section 2: Tags (12px spacing)**
- Tag display: Horizontal scrolling row or wrapping
- Tag style: 
  - Background: Primary color, 15% opacity
  - Border: 1px primary, 30% opacity
  - Border radius: 16px (pill shape)
  - Padding: 6px horizontal, 4px vertical
  - Text: 12px, semibold, primary color
  - Close button on hover (remove tag)

- Add tag button:
  - Style: Primary color, outlined
  - Icon: Plus icon
  - Behavior: Click to open tag menu or input field

**Section 3: Metadata (spacing 8px between items)**
- Created: "Jan 21, 2024 3:45 PM" (12px, secondary)
- Modified: Same format
- File size: "2.4 MB" (12px, secondary)
- Dimensions: "1920 x 1080 px" (12px, secondary)
- Format: "PNG" (12px, secondary)
- AI Analyzed: Checkmark icon + "Yes, on Jan 21" (12px, secondary)

**Section 4: Actions (16px top spacing)**
- Button group: Vertical or horizontal depending on space
  - Export as PNG (primary button, 44px height)
  - Export as PDF (secondary button)
  - Save to Folder (tertiary button)
  - Delete (danger button, red)

#### 4. **AI Insights Panel**
**Objective:** Rich presentation of AI analysis results

**Panel Structure:**
```
┌─ AI INSIGHTS ──────────────────────────────────────┐
│ [Refresh] [Expand] [Settings]                      │
├────────────────────────────────────────────────────┤
│
│ DESIGN STYLE                                       │
│ Modern Minimalist with Glassmorphic Elements      │
│ Confidence: 94%  [────████────]                    │
│
│ COLOR ANALYSIS                                     │
│ [#FF6B35 Primary] [#FFFFFF Background]             │
│ [#1A1A1A Text] [#E5E7EB Border]                    │
│ Harmony: Complementary                             │
│
│ TYPOGRAPHY                                         │
│ Primary Font: Inter, San Francisco                │
│ Heading Scale: 32px → 14px                         │
│ Line Height: 1.5x (body), 1.2x (headings)         │
│
│ LAYOUT PATTERNS                                    │
│ • Grid-based layout (24px spacing)                 │
│ • Card component system                            │
│ • Sidebar navigation                               │
│ • Modal overlays                                   │
│
│ ACCESSIBILITY                                      │
│ ✓ Color contrast (WCAG AA)                         │
│ ✓ Touch targets (44px minimum)                     │
│ ○ Semantic HTML (N/A - image-based)                │
│ Status: Good                                       │
│
└────────────────────────────────────────────────────┘
```

**Content Sections:**

**Section: Design Style**
- Description: 1-2 sentence natural language description
- Confidence: Progress bar (0-100%)
- Style tags: Inline pills (minimalist, glassmorphic, etc.)

**Section: Color Analysis**
- Color grid display:
  - 4-6 dominant colors shown as 48x48px swatches
  - Color on click: Show detailed info
    - Hex/RGB/HSL values (copyable)
    - Usage: "Primary action, hover states"
    - Accessibility: Contrast ratio with other colors
  - Clicking swatch: Copy to clipboard with toast notification

**Section: Typography**
- Primary font family + fallbacks
- Heading scale (sizes from largest to smallest)
- Line heights
- Letter spacing
- Font weights used

**Section: Layout Patterns**
- Bulleted list of identified patterns
- Each pattern on click: Show highlighted area in image overlay
- Pattern categories: Grid, Hierarchy, Spacing, Components

**Section: Accessibility Analysis**
- Checklist items with status indicators (✓, ✗, ○)
- Color contrast ratios
- Touch target sizes
- Text hierarchy
- Overall accessibility score (1-100)

**Section: Design System**
- Detected design system: Material Design, iOS HIG, Custom, etc.
- Consistency score: 1-100%
- Recommendations for improvements

**Interactive Features:**
- Copy buttons for technical details (hex codes, font names)
- Expand/collapse sections
- Refresh button: Re-analyze with AI
- Export button: Save analysis as PDF/JSON
- Search/filter: Find specific analysis items

#### 5. **Color Palette Interactive Display**
**Objective:** Rich, interactive color palette explorer

**Display Options:**
1. **Swatch Grid** (default)
   - 2x3 grid of color swatches (each 80x80px)
   - Show color hex code below each
   - On hover: Show RGB, HSL, and copy button
   - On click: Expand to detailed view

2. **Expanded Color View:**
   - Larger swatch (160x160px)
   - Color name (AI-generated or standard)
   - Hex: #FF6B35 (copy button)
   - RGB: rgb(255, 107, 53)
   - HSL: hsl(15, 100%, 61%)
   - Usage context: "Primary actions, highlights"
   - Accessibility: WCAG contrast scores against other colors
   - Variations: Show tints/shades (lighter/darker versions)

3. **Harmony View:**
   - Show color relationships
   - Complementary colors
   - Analogous colors
   - Triadic combinations
   - Visual representation with connecting lines

**Accessibility Indicators:**
- Contrast checker: Show if colors meet WCAG AA/AAA
- Color blindness simulator: View palette as seen by various color blindness types
- Indicator icons: ✓ (pass), ⚠ (warning), ✗ (fail)

#### 6. **Related Designs / Recommendations**
**Location:** Below main content

**Specifications:**
- Title: "Similar Designs" or "Design Recommendations"
- Layout: Horizontal scrolling carousel
- Items: 4-6 items visible at once
- Item style: Similar to grid cards but smaller (120px height)
- Navigation: Left/right arrow buttons (show on hover)
- Infinite scroll: Loop back to beginning

**Filtering Options:**
- By style: "Minimalist", "Glassmorphic", etc.
- By color: Click primary color to find similar palettes
- By pattern: "Grid layouts", "Card designs", etc.
- Distance metric: Show relevance score (0-100%)

**Item Card (in carousel):**
- Image: Thumbnail (120px height)
- Overlay on hover: Shows similarity metrics (style match: 87%, colors: 94%)
- Click: Opens that design's detail view

#### 7. **Header Toolbar**
**Location:** Top of detail screen

**Components (left to right):**
- Back button (arrow left icon)
- Title display or "Screenshot Details" (centered, heading 3)
- Spacer (flex)
- Star icon (favorite toggle) - outline when unfavorited, filled when favorited
- Export dropdown (⬇️ icon)
  - PNG
  - PDF
  - JSON (analysis)
- More menu (⋯ icon)
  - Copy link
  - Share
  - Open in browser (if applicable)
  - Move to folder
  - Delete

**Dimensions:** 48px height, 12px padding horizontal

#### 8. **Design Pattern Visualization**
**Objective:** Highlight identified patterns in the image

**Interactive Pattern Overlays:**
- When user clicks a pattern in the list (e.g., "Grid-based layout")
- Semi-transparent overlay appears on image
- Highlighted area: Light primary color, 20% opacity
- Annotation label: Float above/beside highlighted area
- Multiple overlays: Layer colors or use arrows/lines to point

**Implementation:**
- Use `CustomPainter` to draw overlays on image
- Bounding boxes or freeform shapes depending on pattern
- Animation: Fade in 200ms, fade out 200ms

---

### Implementation Checklist for Enhancement Area 4

- [ ] Refactor detail screen layout to responsive 3-column system
- [ ] Enhance image viewer with zoom/pan functionality
- [ ] Create metadata panel with editable fields
- [ ] Design and implement AI insights section
- [ ] Create interactive color palette display
- [ ] Implement color accessibility checker (WCAG)
- [ ] Add color blindness simulator
- [ ] Create related designs carousel
- [ ] Design pattern visualization with overlays
- [ ] Implement fullscreen image viewer
- [ ] Add export options (PNG, PDF, JSON)
- [ ] Create detailed insights sections (collapsible)
- [ ] Implement copy-to-clipboard for technical values
- [ ] Add refresh/re-analyze functionality
- [ ] Test responsiveness and accessibility
- [ ] Optimize performance (image loading, rendering)

---

## Enhancement Area 5: Settings Screen

### Current State
- Basic vertical layout
- Input fields for API keys and configurations
- Toggle switches for theme
- Limited organization and grouping
- Unclear MCP server controls
- Missing advanced settings

### Enhancement Objectives
1. Organized settings with sections and collapsible groups
2. Improved form design with better visual hierarchy
3. Enhanced toggle and control components
4. MCP server configuration UI overhaul
5. Advanced settings with explanatory tooltips
6. Settings validation and feedback

### Detailed Technical Specification

#### 1. **Settings Layout Structure**
**Objective:** Organized, scannable settings interface

**Layout (scrollable panel):**
```
┌─────────────────────────────────────────────────────┐
│ [Back] SETTINGS                                     │
├─────────────────────────────────────────────────────┤
│
│ APPEARANCE                                          │  <- Section header
│ ├─ Theme Mode: [Light] [Dark] [System]             │  <- Grouped control
│ ├─ Compact Mode: [Off] ━━━━━ [On]                  │  <- Toggle
│ ├─ Accent Color: [Primary Color Swatch]            │  <- Visual selector
│
│ AI & LLM SERVICES                                   │  <- Collapsible section
│ [⋁] Currently Using: OpenAI (GPT-4)                │
│     ├─ Provider: [Dropdown]                        │
│     ├─ API Key: [••••••••••••]  [Edit] [Test]      │
│     ├─ Model: [Dropdown] [Refresh Models]          │
│     └─ Settings: [Expand ▶]                        │
│
│ MCP SERVER                                          │  <- Section
│ [⋁] Configuration                                  │
│     ├─ Status: ✓ Connected (localhost:5000)        │
│     ├─ Port: [5000] [Apply]                        │
│     ├─ Auto-start: [On] ━━━━ [Off]                 │
│     ├─ Logging Level: [Debug] ▼                    │
│     └─ [Restart] [View Logs]                       │
│
│ DATA & STORAGE                                      │  <- Section
│ [⋁] Library Location: /Users/name/ADH-Library      │
│     ├─ [Change Location]                           │
│     ├─ Library Size: 4.2 GB / 10 GB                │
│     └─ [Clean Up Cache]                            │
│
│ KEYBOARD SHORTCUTS                                  │ <- Section
│ [⋁] [Search Shortcuts List]                        │
│     • Cmd+K: Search                                │
│     • Cmd+N: New Screenshot                        │
│     • Cmd+S: Star Favorite                         │
│     ...                                            │
│
│ ABOUT                                              │
│ Version: 0.1.0                                     │
│ © 2024 ADH • [Privacy Policy] [Terms]              │
│
└─────────────────────────────────────────────────────┘
```

**Dimensions:**
- Panel width: 600px (fixed or max-width on wide screens)
- Centered in content area with 24px margins
- Section padding: 24px top, 12px between items
- Item height: Varies by type (40-60px)

#### 2. **Section Design**
**Objective:** Clear organization and visual hierarchy

**Section Header:**
- Typography: 13px, 600 weight, all-caps, secondary text
- Color: Secondary text color
- Top margin: 24px (first section), 32px (subsequent)
- Bottom margin: 12px
- Optional background: Subtle layer 2 color (10% opacity)
- Padding: 12px left, 0 top/bottom

**Collapsible Section:**
- Leading chevron: Rotate 90° on expand
- Click to toggle
- State persists in local storage
- Animation: 200ms ease for content slide

#### 3. **Form Controls Enhancement**
**Objective:** Modern, accessible form components

**Text Input Fields:**
- Height: 44px (touch-friendly)
- Padding: 12px horizontal, 10px vertical
- Border: 1px borderLight color
- Border radius: 8px (medium)
- Background: Background card color
- Focus state: 2px primary border, subtle glow
- Placeholder: Secondary text color, italic optional
- Error state: 2px error color border, helper text below in red
- Disabled state: 50% opacity, not-allowed cursor

**Password Field (for API keys):**
- Mask text by default
- Show/hide toggle: Eye icon on right, 12px from edge
- Copy button: Clipboard icon, shows "Copied" toast on click
- Clear button: X icon on right (if not showing password)

**Dropdown/Select:**
- Height: 44px
- Border: Same as text input
- Arrow: CupertinoIcons.down, 12px right
- Opened: Shows popup menu with items
- Selected item: Checkmark, primary color text
- Items: 44px height each, 12px padding
- Scrollable if > 8 items

**Toggle/Switch:**
- Size: 44px × 24px (3:1 ratio, macOS standard)
- Colors:
  - Off: Gray background (#E5E7EB light, #3A3A3C dark)
  - On: Primary color background
- Knob: White circle, animation 200ms ease on toggle
- Touch target: 44x44px (include padding)

**Button Styles (for settings):**
- Primary: Primary color background, white text, 44px height
- Secondary: Gray background, primary text, 44px height
- Tertiary: Transparent, text color (info color), 44px height
- Danger: Error color background, white text
- Icon buttons: 40x40px, hover background highlight

#### 4. **LLM/AI Service Configuration**
**Objective:** Clear, organized AI provider setup

**Provider Selection:**
- Dropdown: "OpenAI", "Google Gemini", "OpenRouter"
- Selection shows related config section

**OpenAI Configuration:**
```
Provider: [OpenAI ▼]
Status: ✓ Connected

API Key
[••••••••••••••••••••] [View] [Edit] [Test]
Helper text: "Get your API key from platform.openai.com"
[?] Info icon on hover: Shows full key (masked except last 4 chars)

Model Selection
Current: [GPT-4 ▼]
Refresh Models [↻] (triggers fetch)
Available: GPT-4, GPT-4 Turbo, GPT-3.5 Turbo

Temperature: [←───◯───→] 0.7
Helpers: "Lower = deterministic, Higher = creative"

Max Tokens: [4000]
Helper: "Maximum tokens per request"
```

**Google Gemini Configuration:** (similar structure)

**Status Indicators:**
- Connected: Green dot + "Connected" text
- Testing: Spinner + "Testing connection..."
- Error: Red dot + "Connection failed"
- Update helper text below with error message if failed

**Test Connectivity Button:**
- Action: Send test request to API
- Loading state: Shows spinner, button disabled
- Success: Toast "Successfully connected to OpenAI"
- Error: Toast with error message + details

#### 5. **MCP Server Configuration**
**Objective:** Clear, user-friendly server setup

**Server Status Section:**
- Large status indicator at top
  - Connected: Green circle, "Connected to MCP Server"
  - Disconnected: Red circle, "MCP Server Offline"
  - Error: Yellow circle, "Connection Error"
  - Starting: Blue spinner, "Starting MCP Server..."

**Configuration Fields:**
- **Port Number:**
  - Field: Numeric input, 44px height
  - Validation: 1000-65535
  - Current value: 5000 (default)
  - Error state: "Port must be between 1000 and 65535"
  - Button: [Apply] triggers restart

- **Auto-start on App Launch:**
  - Toggle: 44x24px
  - Description: "Automatically start MCP server when opening ADH"

- **Logging Level:**
  - Dropdown: "Debug", "Info", "Warning", "Error"
  - Helps with troubleshooting
  - Change persists after restart

**Advanced Settings (collapsible):**
- Command override: Allow custom MCP start command
- Environment variables: Input fields for custom vars
- Timeout: Seconds to wait for server startup (5-30s)
- Max connections: Number of concurrent clients

**Action Buttons:**
- Restart Server: Stops and restarts the MCP process
  - Loading state: "Restarting..." with spinner
  - Duration: Show "Took X seconds"
- View Logs: Opens logs in external viewer or inline panel
- Reset to Defaults: Confirmation dialog before resetting
- Help: Link to MCP server documentation

**Server Health Indicator:**
- Uptime: "Running for 2 hours 34 minutes"
- Memory usage: "Using 45 MB"
- Requests processed: "124 requests processed"
- Last request: "2 seconds ago"

#### 6. **Data & Storage Management**
**Objective:** Clear visibility and control over data

**Library Location:**
```
Library Location
/Users/username/Documents/ADH-Library

[Change Location]  <- Opens file picker dialog
```

**Storage Overview:**
- Visual breakdown: Pie chart or horizontal bar
  - Screenshots: 3.8 GB (70%)
  - AI Analyses: 200 MB (5%)
  - Cache: 150 MB (3%)
  - Other: 52 MB (2%)
  
- Details: "4.2 GB of 10 GB used (42% full)"
- Color coding: Screenshots in primary, cache in yellow, etc.

**Actions:**
- Refresh size calculation: [↻] button
- Clean cache: [Clean Cache] button with confirmation
- Export data: [Export Library] button
- Reset library: [Reset] with 3-step confirmation

**Cache Settings:**
- Cache enabled: Toggle
- Max cache size: [1000] MB
- Clear on exit: Toggle
- Clear cache now: [Clear Cache] button

#### 7. **Keyboard Shortcuts**
**Objective:** Discoverable keyboard shortcuts

**Shortcuts List:**
```
KEYBOARD SHORTCUTS

Search & Navigation
Cmd+K         Search
Cmd+N         New Screenshot
Cmd+E         Export
Cmd+Q         Quit

Editing
Cmd+S         Toggle Favorite
Cmd+C         Copy
Cmd+V         Paste
Cmd+Z         Undo
Cmd+Shift+Z   Redo

View
Cmd+1         Grid View
Cmd+2         List View
Cmd+,         Settings
Cmd+?         Help
```

**Features:**
- Searchable: Search box at top filters shortcuts
- Copy shortcut: Click to copy to clipboard
- Edit custom: [+] button to add custom shortcuts
- Reset: [Reset to Defaults] button

#### 8. **About & Support**
**Objective:** Version info and helpful links

**Section Content:**
```
ABOUT

App Name: AI Design Inspiration Hub
Version: 0.1.0 (Build 12)
© 2024 by [Author/Company]

[Check for Updates]  <- Checks version and shows changelog

LINKS
[Privacy Policy] [Terms of Service] [Report Bug]
[Documentation] [GitHub Repository] [Support]

Device Information (collapsible)
macOS version: 14.1.2
Flutter version: 3.16.0
App data location: /Users/username/.adh/
```

#### 9. **Settings Validation & Feedback**
**Objective:** Prevent errors and provide helpful guidance

**Validation Rules:**
- API keys: Non-empty, shows as masked dots
- Port numbers: Valid range 1000-65535
- Library path: Valid directory path
- Dropdown selections: Pre-selected with current value

**Helper Text (always visible):**
- Below each field: Subtle secondary text explaining purpose
- Format: "What this setting does and why"
- Max length: 1-2 lines

**Error Messages:**
- Location: Below field, error color (red)
- Format: "Error: Brief description of what went wrong"
- Example: "Error: Invalid API key format"

**Success Feedback:**
- Toast notifications for successful actions
- Location: Bottom-right of screen
- Duration: 3 seconds
- Icon: Checkmark, primary color
- Message: "Settings saved successfully"

**Confirmation Dialogs:**
- Actions with consequences (delete, reset) show confirmation
- Format: Title, description, [Cancel] [Confirm] buttons
- Example: "Reset all settings to default? This cannot be undone."

---

### Implementation Checklist for Enhancement Area 5

- [ ] Refactor settings screen layout with sections
- [ ] Create reusable form control components (TextInput, Dropdown, Toggle)
- [ ] Implement section headers with collapse/expand
- [ ] Redesign LLM provider configuration UI
- [ ] Redesign MCP server configuration panel
- [ ] Add server status indicator with real-time updates
- [ ] Create data & storage management section
- [ ] Add keyboard shortcuts discovery section
- [ ] Implement validation and error messaging
- [ ] Add help/info tooltips to settings fields
- [ ] Create success/error toast notifications
- [ ] Add confirmation dialogs for destructive actions
- [ ] Test keyboard navigation and accessibility
- [ ] Implement settings persistence and state management
- [ ] Add visual feedback for loading/processing states
- [ ] Test on different window sizes

---

## Cross-Cutting Concerns

### Technical Debt & Accessibility
As part of these enhancements, address:
1. **Deprecated APIs:** Update to latest Flutter/macos_ui versions
2. **Accessibility:**
   - Color contrast (WCAG AA minimum)
   - Touch targets (44px minimum on desktop)
   - Keyboard navigation (Tab, arrow keys, ESC)
   - Screen reader support (semantic structure)
3. **Performance:**
   - Image optimization and lazy loading
   - Rebuild optimization (use more const)
   - Memory management for large libraries
4. **Testing:**
   - Widget tests for new components
   - Integration tests for workflows
   - Visual regression tests for theme changes

### Design System Documentation
Create design documentation:
- Color palette specification (hex codes, usage)
- Typography scale and weights
- Shadow/elevation system definitions
- Border radius and spacing scales
- Component specifications
- Interaction patterns
- Accessibility guidelines

### Implementation Priority
**Phase 1 (Week 1-2):** Visual Design & Theme
**Phase 2 (Week 2-3):** Navigation & Sidebar
**Phase 3 (Week 3-4):** Grid/List Views
**Phase 4 (Week 4-5):** Detail Screen
**Phase 5 (Week 5-6):** Settings & Polish

---

## Success Metrics

### Visual Quality
- Design system fully implemented and documented
- Zero hardcoded colors (all use AppTheme)
- Smooth animations and transitions throughout
- Professional appearance in both light/dark themes

### User Experience
- Navigation intuitive and discoverable
- Interactive elements have clear feedback
- Empty/error states helpful and beautiful
- Settings organized and understandable

### Technical Excellence
- All widgets use modular components
- Tests passing (90%+ coverage)
- No deprecated API usage
- Performance optimized (60 FPS on most interactions)
- Accessibility standards met (WCAG AA)

---

**Next Steps:**
1. Review this specification with design/product team
2. Identify any conflicting requirements or adjustments
3. Create detailed Figma/design mockups based on specs
4. Break down into actionable tasks/PRs
5. Implement incrementally with user validation
