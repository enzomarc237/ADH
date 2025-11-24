# Database Schema Specification

## Document Information
- **Version**: 1.0.0
- **Last Updated**: 2024-11-07
- **Status**: Draft
- **Target Audience**: Developers, Database Administrators

## Overview

This document defines the SQLite database schema for the AI Design Inspiration Hub application, including table structures, relationships, constraints, and indexing strategies.

## Definitions

- **SQLite**: Embedded SQL database engine
- **BLOB**: Binary Large Object data type
- **UUID**: Universally Unique Identifier stored as TEXT
- **ISO8601**: International date/time format standard
- **Foreign Key**: Reference to primary key in another table

## Database Configuration

### Database Engine
- SQLite version 3.0 or higher
- File-based storage
- ACID compliance enabled
- Foreign key constraints enabled

### File Location
```
{application_documents_directory}/ai_design_hub.db
```

### Connection Settings
```sql
PRAGMA foreign_keys = ON;
PRAGMA journal_mode = WAL;
PRAGMA synchronous = NORMAL;
```

## Table Definitions

### 1. Screenshots Table

**Purpose**: Store screenshot metadata and file references

```sql
CREATE TABLE screenshots (
    id TEXT PRIMARY KEY NOT NULL,
    title TEXT,
    description TEXT,
    image_path TEXT NOT NULL,
    creation_date TEXT NOT NULL,
    source_url TEXT,
    upload_timestamp TEXT NOT NULL,
    file_size_bytes INTEGER,
    image_width INTEGER,
    image_height INTEGER,
    CONSTRAINT chk_id_format CHECK (length(id) = 36),
    CONSTRAINT chk_creation_date_format CHECK (creation_date LIKE '____-__-__T__:__:__.___Z' OR creation_date LIKE '____-__-__T__:__:__.___+__:__' OR creation_date LIKE '____-__-__T__:__:__.___-__:__'),
    CONSTRAINT chk_upload_timestamp_format CHECK (upload_timestamp LIKE '____-__-__T__:__:__.___Z' OR upload_timestamp LIKE '____-__-__T__:__:__.___+__:__' OR upload_timestamp LIKE '____-__-__T__:__:__.___-__:__'),
    CONSTRAINT chk_file_size_positive CHECK (file_size_bytes IS NULL OR file_size_bytes > 0),
    CONSTRAINT chk_image_dimensions_positive CHECK (
        (image_width IS NULL AND image_height IS NULL) OR 
        (image_width > 0 AND image_height > 0)
    )
);
```

**Field Specifications**:
- `id`: UUID in canonical format (36 characters with hyphens)
- `title`: Optional human-readable title (max 255 characters)
- `description`: Optional detailed description (unlimited length)
- `image_path`: Absolute file system path to image file
- `creation_date`: ISO8601 datetime when screenshot was originally created
- `source_url`: Optional URL where screenshot was sourced from
- `upload_timestamp`: ISO8601 datetime when screenshot was uploaded to system
- `file_size_bytes`: File size in bytes (positive integer)
- `image_width`: Image width in pixels (positive integer)
- `image_height`: Image height in pixels (positive integer)

### 2. Tags Table

**Purpose**: Store unique tag definitions

```sql
CREATE TABLE tags (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE,
    created_at TEXT NOT NULL,
    CONSTRAINT chk_tag_name_not_empty CHECK (length(trim(name)) > 0),
    CONSTRAINT chk_created_at_format CHECK (created_at LIKE '____-__-__T__:__:__.___Z' OR created_at LIKE '____-__-__T__:__:__.___+__:__' OR created_at LIKE '____-__-__T__:__:__.___-__:__')
);
```

**Field Specifications**:
- `id`: Auto-incrementing integer primary key
- `name`: Unique tag name (case-sensitive, trimmed)
- `created_at`: ISO8601 datetime when tag was first created

### 3. Categories Table

**Purpose**: Store hierarchical category definitions

```sql
CREATE TABLE categories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE,
    parent_id INTEGER,
    created_at TEXT NOT NULL,
    CONSTRAINT chk_category_name_not_empty CHECK (length(trim(name)) > 0),
    CONSTRAINT chk_created_at_format CHECK (created_at LIKE '____-__-__T__:__:__.___Z' OR created_at LIKE '____-__-__T__:__:__.___+__:__' OR created_at LIKE '____-__-__T__:__:__.___-__:__'),
    FOREIGN KEY (parent_id) REFERENCES categories(id) ON DELETE SET NULL
);
```

**Field Specifications**:
- `id`: Auto-incrementing integer primary key
- `name`: Unique category name (case-sensitive, trimmed)
- `parent_id`: Optional reference to parent category for hierarchy
- `created_at`: ISO8601 datetime when category was created

### 4. Screenshot_Tags Table

**Purpose**: Many-to-many relationship between screenshots and tags

```sql
CREATE TABLE screenshot_tags (
    screenshot_id TEXT NOT NULL,
    tag_id INTEGER NOT NULL,
    assigned_at TEXT NOT NULL,
    PRIMARY KEY (screenshot_id, tag_id),
    CONSTRAINT chk_assigned_at_format CHECK (assigned_at LIKE '____-__-__T__:__:__.___Z' OR assigned_at LIKE '____-__-__T__:__:__.___+__:__' OR assigned_at LIKE '____-__-__T__:__:__.___-__:__'),
    FOREIGN KEY (screenshot_id) REFERENCES screenshots(id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
);
```

**Field Specifications**:
- `screenshot_id`: Reference to screenshots table
- `tag_id`: Reference to tags table
- `assigned_at`: ISO8601 datetime when tag was assigned to screenshot

### 5. Screenshot_Categories Table

**Purpose**: Many-to-many relationship between screenshots and categories

```sql
CREATE TABLE screenshot_categories (
    screenshot_id TEXT NOT NULL,
    category_id INTEGER NOT NULL,
    assigned_at TEXT NOT NULL,
    PRIMARY KEY (screenshot_id, category_id),
    CONSTRAINT chk_assigned_at_format CHECK (assigned_at LIKE '____-__-__T__:__:__.___Z' OR assigned_at LIKE '____-__-__T__:__:__.___+__:__' OR assigned_at LIKE '____-__-__T__:__:__.___-__:__'),
    FOREIGN KEY (screenshot_id) REFERENCES screenshots(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
);
```

**Field Specifications**:
- `screenshot_id`: Reference to screenshots table
- `category_id`: Reference to categories table
- `assigned_at`: ISO8601 datetime when category was assigned to screenshot

### 6. Design_Specifications Table

**Purpose**: Store AI-extracted design analysis data

```sql
CREATE TABLE design_specifications (
    id TEXT PRIMARY KEY NOT NULL,
    screenshot_id TEXT NOT NULL UNIQUE,
    layout_structure TEXT,
    ui_components TEXT,
    color_palette TEXT NOT NULL,
    typography TEXT,
    general_design_info TEXT,
    analysis_timestamp TEXT NOT NULL,
    analysis_engine_version TEXT,
    CONSTRAINT chk_id_format CHECK (length(id) = 36),
    CONSTRAINT chk_analysis_timestamp_format CHECK (analysis_timestamp LIKE '____-__-__T__:__:__.___Z' OR analysis_timestamp LIKE '____-__-__T__:__:__.___+__:__' OR analysis_timestamp LIKE '____-__-__T__:__:__.___-__:__'),
    FOREIGN KEY (screenshot_id) REFERENCES screenshots(id) ON DELETE CASCADE
);
```

**Field Specifications**:
- `id`: UUID in canonical format
- `screenshot_id`: Unique reference to screenshots table (one-to-one relationship)
- `layout_structure`: JSON string containing layout analysis data
- `ui_components`: JSON string containing detected UI components
- `color_palette`: JSON string containing extracted colors (required)
- `typography`: JSON string containing font and text analysis
- `general_design_info`: JSON string containing additional design metadata
- `analysis_timestamp`: ISO8601 datetime when analysis was performed
- `analysis_engine_version`: Version identifier of analysis engine used

## JSON Schema Definitions

### Layout Structure JSON Schema
```json
{
  "type": "object",
  "properties": {
    "type": {"type": "string", "enum": ["horizontal", "vertical", "grid", "balanced", "unknown"]},
    "description": {"type": ["string", "null"]},
    "properties": {
      "type": "object",
      "additionalProperties": true
    }
  },
  "required": ["type"]
}
```

### UI Components JSON Schema
```json
{
  "type": "array",
  "items": {
    "type": "object",
    "properties": {
      "type": {"type": "string"},
      "label": {"type": ["string", "null"]},
      "bounding_box": {
        "type": ["object", "null"],
        "properties": {
          "x": {"type": "number", "minimum": 0},
          "y": {"type": "number", "minimum": 0},
          "width": {"type": "number", "minimum": 0},
          "height": {"type": "number", "minimum": 0}
        },
        "required": ["x", "y", "width", "height"]
      },
      "properties": {
        "type": "object",
        "additionalProperties": true
      }
    },
    "required": ["type"]
  }
}
```

### Color Palette JSON Schema
```json
{
  "type": "array",
  "items": {
    "type": "object",
    "properties": {
      "hex": {
        "type": "string",
        "pattern": "^#[0-9A-Fa-f]{6}$"
      },
      "role": {
        "type": ["string", "null"],
        "enum": ["primary", "secondary", "accent", "background", "text", "border", null]
      },
      "usage_context": {"type": ["string", "null"]},
      "proportion": {
        "type": ["number", "null"],
        "minimum": 0,
        "maximum": 1
      }
    },
    "required": ["hex"]
  },
  "minItems": 1
}
```

### Typography JSON Schema
```json
{
  "type": "array",
  "items": {
    "type": "object",
    "properties": {
      "font_family": {"type": ["string", "null"]},
      "font_size_px": {"type": ["number", "null"], "minimum": 1},
      "font_weight": {"type": ["string", "number", "null"]},
      "font_style": {"type": ["string", "null"], "enum": ["normal", "italic", "oblique", null]},
      "line_height_ratio": {"type": ["number", "null"], "minimum": 0.5},
      "color_hex": {"type": ["string", "null"], "pattern": "^#[0-9A-Fa-f]{6}$"},
      "sample_text": {"type": ["string", "null"]},
      "context": {"type": ["string", "null"]}
    }
  }
}
```

## Indexing Strategy

### Primary Indexes
```sql
-- Automatically created for PRIMARY KEY constraints
-- screenshots(id)
-- tags(id)
-- categories(id)
-- design_specifications(id)
-- screenshot_tags(screenshot_id, tag_id)
-- screenshot_categories(screenshot_id, category_id)
```

### Secondary Indexes
```sql
-- Performance optimization for common queries
CREATE INDEX idx_screenshots_upload_timestamp ON screenshots(upload_timestamp);
CREATE INDEX idx_screenshots_creation_date ON screenshots(creation_date);
CREATE INDEX idx_screenshots_title ON screenshots(title) WHERE title IS NOT NULL;
CREATE INDEX idx_tags_name ON tags(name);
CREATE INDEX idx_categories_name ON categories(name);
CREATE INDEX idx_categories_parent_id ON categories(parent_id) WHERE parent_id IS NOT NULL;
CREATE INDEX idx_design_specifications_screenshot_id ON design_specifications(screenshot_id);
CREATE INDEX idx_design_specifications_analysis_timestamp ON design_specifications(analysis_timestamp);
```

### Full-Text Search Indexes
```sql
-- Enable full-text search on screenshot descriptions
CREATE VIRTUAL TABLE screenshots_fts USING fts5(
    title, 
    description, 
    content='screenshots', 
    content_rowid='rowid'
);

-- Triggers to maintain FTS index
CREATE TRIGGER screenshots_fts_insert AFTER INSERT ON screenshots BEGIN
    INSERT INTO screenshots_fts(rowid, title, description) 
    VALUES (new.rowid, new.title, new.description);
END;

CREATE TRIGGER screenshots_fts_delete AFTER DELETE ON screenshots BEGIN
    INSERT INTO screenshots_fts(screenshots_fts, rowid, title, description) 
    VALUES('delete', old.rowid, old.title, old.description);
END;

CREATE TRIGGER screenshots_fts_update AFTER UPDATE ON screenshots BEGIN
    INSERT INTO screenshots_fts(screenshots_fts, rowid, title, description) 
    VALUES('delete', old.rowid, old.title, old.description);
    INSERT INTO screenshots_fts(rowid, title, description) 
    VALUES (new.rowid, new.title, new.description);
END;
```

## Data Integrity Rules

### Referential Integrity
- All foreign key constraints must be enforced
- Cascade deletes for dependent records
- Set NULL for optional references

### Data Validation
- UUID format validation for all ID fields
- ISO8601 datetime format validation
- Positive integer constraints for sizes and dimensions
- JSON format validation for design specification fields
- Hex color format validation in JSON schemas

### Business Rules
- Each screenshot must have at least one color in its palette
- Screenshot file paths must be absolute and accessible
- Tag and category names must be unique and non-empty
- Design specifications have one-to-one relationship with screenshots

## Migration Strategy

### Version Control
- Schema version stored in `PRAGMA user_version`
- Migration scripts numbered sequentially
- Backward compatibility maintained for at least 2 versions

### Migration Example
```sql
-- Migration from version 1 to version 2
PRAGMA user_version = 2;

-- Add new column with default value
ALTER TABLE screenshots ADD COLUMN file_size_bytes INTEGER;

-- Update existing records
UPDATE screenshots SET file_size_bytes = 0 WHERE file_size_bytes IS NULL;
```

## Backup and Recovery

### Backup Requirements
- Daily automatic backups of database file
- Export functionality for JSON format
- Backup retention for 30 days minimum

### Recovery Procedures
- Database file restoration from backup
- JSON import for data recovery
- Integrity check after recovery operations

## Performance Considerations

### Query Optimization
- Use prepared statements for all queries
- Implement connection pooling for concurrent access
- Monitor query execution plans
- Regular VACUUM operations for space reclamation

### Storage Optimization
- Compress JSON fields where appropriate
- Archive old records based on retention policy
- Monitor database file size growth

## Security Requirements

### Access Control
- Database file permissions restricted to application user
- No direct database access from external applications
- Encrypted storage for sensitive metadata

### Data Protection
- No personally identifiable information stored
- Image paths use relative references where possible
- Secure deletion of removed records
