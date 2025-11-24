# Image Analysis Service Specification

## Document Information
- **Version**: 1.0.0
- **Last Updated**: 2024-11-07
- **Status**: Draft
- **Target Audience**: Developers, AI Engineers

## Overview

The Image Analysis Service automatically extracts design specifications from uploaded UI screenshots, providing structured data for AI agents to understand design patterns, color schemes, and layout structures.

## Definitions

- **Color Palette**: Set of dominant colors extracted from an image with usage context
- **Layout Analysis**: Structural analysis of UI element arrangement and hierarchy
- **UI Component**: Identifiable interface element (button, input, text, etc.)
- **Typography Analysis**: Text-related design properties extraction
- **Bounding Box**: Rectangular coordinates defining element position and size
- **Dominant Color**: Color with highest frequency or visual importance in image

## Service Architecture

### Processing Pipeline
1. **Image Loading**: Load and validate image file
2. **Preprocessing**: Resize, normalize, and prepare image for analysis
3. **Color Extraction**: Identify dominant colors and calculate proportions
4. **Layout Analysis**: Analyze structural composition and arrangement
5. **Component Detection**: Identify UI elements and their properties
6. **Typography Extraction**: Detect text elements and font properties
7. **Specification Generation**: Compile results into structured format

### Supported Image Formats
- PNG (Portable Network Graphics)
- JPEG/JPG (Joint Photographic Experts Group)
- WebP (Web Picture format)
- SVG (Scalable Vector Graphics) - rasterized for analysis

### Image Constraints
- **Maximum File Size**: 50 MB
- **Maximum Dimensions**: 8192 x 8192 pixels
- **Minimum Dimensions**: 32 x 32 pixels
- **Color Depth**: 8-bit per channel minimum

## Analysis Components

### 1. Color Palette Extraction

**Purpose**: Extract dominant colors and their usage context from UI screenshots

**Algorithm**: K-means clustering with perceptual color space conversion

**Input Requirements**:
- Valid image file in supported format
- Image dimensions within constraints

**Output Schema**:
```json
{
  "type": "array",
  "items": {
    "type": "object",
    "properties": {
      "hex": {
        "type": "string",
        "pattern": "^#[0-9A-Fa-f]{6}$",
        "description": "Hexadecimal color code"
      },
      "role": {
        "type": "string",
        "enum": ["primary", "secondary", "accent", "background", "text", "border"],
        "description": "Inferred color role in design"
      },
      "usage_context": {
        "type": "string",
        "description": "Description of where color appears in design"
      },
      "proportion": {
        "type": "number",
        "minimum": 0,
        "maximum": 1,
        "description": "Percentage of image area using this color"
      }
    },
    "required": ["hex", "proportion"]
  },
  "minItems": 1,
  "maxItems": 10
}
```

**Processing Parameters**:
- **Cluster Count**: 5-10 dominant colors
- **Color Space**: LAB for perceptual accuracy
- **Minimum Proportion**: 0.01 (1% of image area)
- **Role Assignment**: Based on position, saturation, and brightness

**Example Output**:
```json
[
  {
    "hex": "#2196F3",
    "role": "primary",
    "usage_context": "Primary buttons and links",
    "proportion": 0.15
  },
  {
    "hex": "#FFFFFF",
    "role": "background",
    "usage_context": "Main background areas",
    "proportion": 0.45
  }
]
```

### 2. Layout Structure Analysis

**Purpose**: Analyze overall layout composition and structural patterns

**Algorithm**: Grid detection and spatial relationship analysis

**Output Schema**:
```json
{
  "type": "object",
  "properties": {
    "type": {
      "type": "string",
      "enum": ["horizontal", "vertical", "grid", "balanced", "unknown"],
      "description": "Primary layout orientation"
    },
    "description": {
      "type": "string",
      "description": "Human-readable layout description"
    },
    "properties": {
      "type": "object",
      "properties": {
        "aspect_ratio": {
          "type": "number",
          "minimum": 0.1,
          "maximum": 10,
          "description": "Width to height ratio"
        },
        "grid_columns": {
          "type": "integer",
          "minimum": 1,
          "maximum": 12,
          "description": "Detected number of grid columns"
        },
        "grid_rows": {
          "type": "integer",
          "minimum": 1,
          "maximum": 20,
          "description": "Detected number of grid rows"
        },
        "primary_direction": {
          "type": "string",
          "enum": ["horizontal", "vertical"],
          "description": "Main content flow direction"
        }
      }
    }
  },
  "required": ["type"]
}
```

**Detection Rules**:
- **Horizontal**: Width > 1.5 * Height, content flows left-to-right
- **Vertical**: Height > 1.5 * Width, content flows top-to-bottom
- **Grid**: Regular spacing patterns detected in both dimensions
- **Balanced**: Roughly square aspect ratio with distributed content
- **Unknown**: No clear pattern detected

### 3. UI Component Detection

**Purpose**: Identify and classify UI elements within screenshots

**Current Implementation**: Basic geometric shape detection
**Future Enhancement**: Machine learning-based component recognition

**Output Schema**:
```json
{
  "type": "array",
  "items": {
    "type": "object",
    "properties": {
      "type": {
        "type": "string",
        "enum": ["button", "input", "text", "image", "icon", "container", "unknown"],
        "description": "Component type classification"
      },
      "label": {
        "type": "string",
        "description": "Human-readable component identifier"
      },
      "bounding_box": {
        "type": "object",
        "properties": {
          "x": {"type": "number", "minimum": 0},
          "y": {"type": "number", "minimum": 0},
          "width": {"type": "number", "minimum": 1},
          "height": {"type": "number", "minimum": 1}
        },
        "required": ["x", "y", "width", "height"],
        "description": "Component position and dimensions in pixels"
      },
      "properties": {
        "type": "object",
        "properties": {
          "confidence": {
            "type": "number",
            "minimum": 0,
            "maximum": 1,
            "description": "Detection confidence score"
          },
          "background_color": {
            "type": "string",
            "pattern": "^#[0-9A-Fa-f]{6}$",
            "description": "Component background color"
          },
          "border_radius": {
            "type": "number",
            "minimum": 0,
            "description": "Border radius in pixels"
          }
        }
      }
    },
    "required": ["type", "bounding_box"]
  }
}
```

**Detection Methods**:
- **Edge Detection**: Canny edge detection for component boundaries
- **Contour Analysis**: Shape classification based on contour properties
- **Color Segmentation**: Group pixels by similar colors
- **Geometric Analysis**: Rectangle, circle, and polygon detection

### 4. Typography Analysis

**Purpose**: Extract text-related design properties from screenshots

**Current Implementation**: Basic text region detection
**Future Enhancement**: OCR integration with font recognition

**Output Schema**:
```json
{
  "type": "array",
  "items": {
    "type": "object",
    "properties": {
      "font_family": {
        "type": "string",
        "description": "Detected or inferred font family name"
      },
      "font_size_px": {
        "type": "number",
        "minimum": 8,
        "maximum": 200,
        "description": "Font size in pixels"
      },
      "font_weight": {
        "type": ["string", "number"],
        "description": "Font weight (normal, bold, 100-900)"
      },
      "font_style": {
        "type": "string",
        "enum": ["normal", "italic", "oblique"],
        "description": "Font style"
      },
      "line_height_ratio": {
        "type": "number",
        "minimum": 0.8,
        "maximum": 3.0,
        "description": "Line height as ratio of font size"
      },
      "color_hex": {
        "type": "string",
        "pattern": "^#[0-9A-Fa-f]{6}$",
        "description": "Text color in hexadecimal"
      },
      "sample_text": {
        "type": "string",
        "maxLength": 100,
        "description": "Sample text content (if OCR available)"
      },
      "context": {
        "type": "string",
        "enum": ["heading", "body", "caption", "button", "label", "unknown"],
        "description": "Text usage context"
      }
    }
  }
}
```

## Service Interface

### Method: analyzeImage

**Purpose**: Perform complete analysis of uploaded image

**Signature**:
```dart
Future<DesignSpecification> analyzeImage(
  String imagePath,
  {AnalysisOptions? options}
)
```

**Parameters**:
- `imagePath`: Absolute file system path to image file
- `options`: Optional analysis configuration parameters

**Returns**: `DesignSpecification` object containing all analysis results

**Exceptions**:
- `ImageNotFoundException`: Image file does not exist
- `UnsupportedImageFormatException`: Image format not supported
- `ImageTooLargeException`: Image exceeds size constraints
- `AnalysisFailedException`: Analysis processing failed

### Analysis Options

**Configuration Schema**:
```dart
class AnalysisOptions {
  final bool extractColors;
  final bool analyzeLayout;
  final bool detectComponents;
  final bool analyzeTypography;
  final int maxColors;
  final double minColorProportion;
  final bool enableOCR;
}
```

**Default Values**:
```dart
AnalysisOptions.defaults() = AnalysisOptions(
  extractColors: true,
  analyzeLayout: true,
  detectComponents: true, // Enabled via LLM
  analyzeTypography: true, // Enabled via LLM
  maxColors: 8,
  minColorProportion: 0.02,
  enableOCR: true // Enabled via LLM
);
```

## Performance Requirements

### Processing Time Constraints
- **Small Images** (< 1MP): < 2 seconds
- **Medium Images** (1-4MP): < 5 seconds
- **Large Images** (4-16MP): < 15 seconds
- **Extra Large Images** (> 16MP): < 30 seconds

### Memory Usage Limits
- **Maximum RAM Usage**: 512 MB per analysis
- **Temporary Storage**: < 100 MB per image
- **Concurrent Analyses**: Maximum 2 simultaneous

### Quality Metrics
- **Color Accuracy**: 95% match with manual color picking
- **Layout Classification**: 85% accuracy on test dataset
- **Processing Success Rate**: 99% for supported formats

## Error Handling

### Error Categories

**Input Validation Errors**:
- Invalid file path
- Unsupported image format
- Image size constraints violated
- Corrupted image file

**Processing Errors**:
- Insufficient memory for analysis
- Analysis algorithm failure
- Timeout during processing
- Disk space insufficient for temporary files

**Output Generation Errors**:
- JSON serialization failure
- Database storage failure
- Invalid analysis results

### Error Response Format
```dart
class AnalysisException implements Exception {
  final String message;
  final AnalysisErrorCode code;
  final Map<String, dynamic>? details;
  
  const AnalysisException(this.message, this.code, [this.details]);
}

enum AnalysisErrorCode {
  imageNotFound,
  unsupportedFormat,
  imageTooLarge,
  processingFailed,
  insufficientMemory,
  timeout,
  invalidResults
}
```

## Testing Requirements

### Unit Tests
- Color extraction accuracy tests
- Layout classification tests
- Error handling validation
- Performance benchmarks

### Integration Tests
- End-to-end analysis pipeline
- Database storage integration
- MCP server data consistency
- Memory usage monitoring

### Test Data Requirements
- **Minimum Test Images**: 100 diverse UI screenshots
- **Format Coverage**: All supported image formats
- **Size Range**: Small to maximum supported dimensions
- **Design Variety**: Mobile, web, desktop interfaces

## Future Enhancements

### Phase 2: Advanced Component Detection
- Machine learning model integration
- TensorFlow Lite for on-device inference
- Pre-trained UI component recognition models
- Custom model training capabilities

### Phase 3: OCR Integration
- Google ML Kit text recognition
- Font family identification
- Text content extraction
- Multi-language support

### Phase 4: Advanced Analysis
- Design pattern recognition
- Accessibility analysis
- Brand consistency checking
- Style guide compliance validation

## Configuration

### Service Configuration File
```json
{
  "analysis_engine": {
    "version": "1.0.0",
    "color_extraction": {
      "algorithm": "kmeans",
      "max_colors": 8,
      "min_proportion": 0.02,
      "color_space": "lab"
    },
    "layout_analysis": {
      "grid_detection_threshold": 0.8,
      "aspect_ratio_tolerance": 0.1
    },
    "performance": {
      "max_processing_time_seconds": 30,
      "max_memory_mb": 512,
      "max_concurrent_analyses": 2
    }
  }
}
```

### Runtime Configuration
- Configuration loaded at service initialization
- Hot-reload support for development
- Validation of all configuration parameters
- Fallback to default values for missing parameters
