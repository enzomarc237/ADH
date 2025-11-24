# Data Export/Import Specification

## Document Information
- **Version**: 1.0.0
- **Last Updated**: 2024-11-07
- **Status**: Draft
- **Target Audience**: Developers, System Administrators

## Overview

This specification defines the data export and import functionality for the AI Design Inspiration Hub, enabling users to backup, migrate, and share their design collections in a standardized JSON format.

## Definitions

- **Export**: Process of converting database records to portable JSON format
- **Import**: Process of loading JSON data into application database
- **Backup**: Complete export of all user data for recovery purposes
- **Migration**: Transfer of data between application instances
- **Incremental Export**: Export of data modified since last export
- **Selective Export**: Export of filtered subset of data

## Export Functionality

### Export Formats

**Primary Format**: JSON (JavaScript Object Notation)
- Human-readable structured data
- Cross-platform compatibility
- Version-controlled schema
- Supports nested objects and arrays

**Future Formats** (Roadmap):
- CSV for tabular data analysis
- XML for enterprise integration
- Binary format for large datasets

### Export Types

#### 1. Complete Export

**Purpose**: Export entire database contents including all screenshots, metadata, and design specifications

**Scope**:
- All screenshot records
- All tags and categories
- All design specifications
- Application settings
- Relationship mappings

**Use Cases**:
- Full system backup
- Migration to new device
- Data archival

#### 2. Selective Export

**Purpose**: Export filtered subset of data based on user criteria

**Filter Options**:
- Date range (creation date, upload date)
- Tags (include/exclude specific tags)
- Categories (include/exclude specific categories)
- File size range
- Image dimensions range

**Use Cases**:
- Sharing specific collections
- Partial data migration
- Targeted backups

#### 3. Incremental Export

**Purpose**: Export only data modified since last export timestamp

**Tracking Mechanism**:
- Last export timestamp stored in application settings
- Modified records identified by comparison with timestamp
- Includes new, updated, and deleted record indicators

**Use Cases**:
- Regular backup updates
- Synchronization between instances
- Change tracking

## Export Schema

### Root Schema Structure

```json
{
  "type": "object",
  "properties": {
    "export_metadata": {
      "$ref": "#/definitions/ExportMetadata"
    },
    "screenshots": {
      "type": "array",
      "items": {"$ref": "#/definitions/Screenshot"}
    },
    "tags": {
      "type": "array",
      "items": {"$ref": "#/definitions/Tag"}
    },
    "categories": {
      "type": "array",
      "items": {"$ref": "#/definitions/Category"}
    },
    "design_specifications": {
      "type": "array",
      "items": {"$ref": "#/definitions/DesignSpecification"}
    }
  },
  "required": ["export_metadata", "screenshots"],
  "additionalProperties": false
}
```

### Export Metadata Schema

```json
{
  "type": "object",
  "properties": {
    "export_version": {
      "type": "string",
      "pattern": "^\\d+\\.\\d+\\.\\d+$",
      "description": "Export format version (semantic versioning)"
    },
    "export_timestamp": {
      "type": "string",
      "format": "date-time",
      "description": "ISO8601 timestamp when export was created"
    },
    "export_type": {
      "type": "string",
      "enum": ["complete", "selective", "incremental"],
      "description": "Type of export performed"
    },
    "application_version": {
      "type": "string",
      "description": "Version of application that created export"
    },
    "total_screenshots": {
      "type": "integer",
      "minimum": 0,
      "description": "Number of screenshots in export"
    },
    "total_file_size_bytes": {
      "type": "integer",
      "minimum": 0,
      "description": "Total size of all image files"
    },
    "filter_criteria": {
      "type": "object",
      "description": "Filter criteria used for selective exports",
      "properties": {
        "date_from": {"type": "string", "format": "date-time"},
        "date_to": {"type": "string", "format": "date-time"},
        "included_tags": {"type": "array", "items": {"type": "string"}},
        "excluded_tags": {"type": "array", "items": {"type": "string"}},
        "included_categories": {"type": "array", "items": {"type": "string"}},
        "excluded_categories": {"type": "array", "items": {"type": "string"}}
      }
    },
    "checksum": {
      "type": "string",
      "pattern": "^[a-f0-9]{64}$",
      "description": "SHA-256 checksum of export data for integrity verification"
    }
  },
  "required": ["export_version", "export_timestamp", "export_type", "application_version", "total_screenshots"]
}
```

### Screenshot Export Schema

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "string",
      "pattern": "^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$"
    },
    "title": {"type": ["string", "null"]},
    "description": {"type": ["string", "null"]},
    "image_path": {"type": "string"},
    "image_data": {
      "type": "string",
      "description": "Base64-encoded image data (optional, for portable exports)"
    },
    "creation_date": {"type": "string", "format": "date-time"},
    "source_url": {"type": ["string", "null"]},
    "upload_timestamp": {"type": "string", "format": "date-time"},
    "file_size_bytes": {"type": ["integer", "null"], "minimum": 0},
    "image_width": {"type": ["integer", "null"], "minimum": 1},
    "image_height": {"type": ["integer", "null"], "minimum": 1},
    "tags": {
      "type": "array",
      "items": {"type": "string"},
      "uniqueItems": true
    },
    "categories": {
      "type": "array",
      "items": {"type": "string"},
      "uniqueItems": true
    }
  },
  "required": ["id", "image_path", "creation_date", "upload_timestamp", "tags", "categories"]
}
```

## Export Process

### Export Workflow

1. **Validation Phase**
   - Verify export parameters
   - Check available disk space
   - Validate filter criteria

2. **Data Collection Phase**
   - Query database based on export type and filters
   - Collect related metadata (tags, categories, specifications)
   - Calculate export statistics

3. **Data Processing Phase**
   - Serialize data to JSON format
   - Optionally embed image data as Base64
   - Generate checksums for integrity

4. **File Generation Phase**
   - Write JSON data to file
   - Compress if requested
   - Update export history

5. **Verification Phase**
   - Validate generated JSON against schema
   - Verify file integrity
   - Log export completion

### Export Options

```dart
class ExportOptions {
  final ExportType type;
  final String outputPath;
  final ExportFilter? filter;
  final bool includeImageData;
  final bool compressOutput;
  final bool validateOutput;
  
  const ExportOptions({
    required this.type,
    required this.outputPath,
    this.filter,
    this.includeImageData = false,
    this.compressOutput = false,
    this.validateOutput = true,
  });
}

enum ExportType { complete, selective, incremental }

class ExportFilter {
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final List<String>? includedTags;
  final List<String>? excludedTags;
  final List<String>? includedCategories;
  final List<String>? excludedCategories;
  final int? minFileSize;
  final int? maxFileSize;
}
```

## Import Functionality

### Import Process

1. **File Validation Phase**
   - Verify file exists and is readable
   - Check file format (JSON)
   - Validate against export schema

2. **Data Validation Phase**
   - Parse JSON structure
   - Validate required fields
   - Check data integrity (checksums)
   - Verify image file references

3. **Conflict Resolution Phase**
   - Identify existing records with same IDs
   - Apply conflict resolution strategy
   - Generate import plan

4. **Data Import Phase**
   - Create database transaction
   - Import screenshots and metadata
   - Import tags and categories
   - Import design specifications
   - Update relationships

5. **Verification Phase**
   - Verify imported data integrity
   - Update import history
   - Generate import report

### Import Options

```dart
class ImportOptions {
  final String inputPath;
  final ConflictResolution conflictResolution;
  final bool validateImages;
  final bool createMissingDirectories;
  final bool preserveTimestamps;
  
  const ImportOptions({
    required this.inputPath,
    this.conflictResolution = ConflictResolution.skip,
    this.validateImages = true,
    this.createMissingDirectories = true,
    this.preserveTimestamps = true,
  });
}

enum ConflictResolution {
  skip,      // Skip conflicting records
  overwrite, // Overwrite existing records
  merge,     // Merge metadata where possible
  rename     // Create new records with modified IDs
}
```

### Import Validation Rules

**Required Field Validation**:
- All required fields must be present
- Field types must match schema
- UUID format validation for IDs
- ISO8601 format validation for timestamps

**Data Integrity Validation**:
- Checksum verification if present
- Image file existence validation
- Relationship consistency checks
- Duplicate ID detection

**Business Logic Validation**:
- Tag and category name uniqueness
- Image file accessibility
- Design specification consistency
- Database constraint compliance

## File Format Specifications

### JSON Export File Structure

```
export_file.json
├── export_metadata (object)
├── screenshots (array)
├── tags (array)
├── categories (array)
└── design_specifications (array)
```

### Compressed Export Format

**Compression**: ZIP format with deflate algorithm
**File Structure**:
```
export_archive.zip
├── data.json (main export data)
├── images/ (optional image files)
│   ├── screenshot_1.png
│   ├── screenshot_2.jpg
│   └── ...
└── manifest.json (file listing and checksums)
```

### Manifest Schema

```json
{
  "type": "object",
  "properties": {
    "format_version": {"type": "string"},
    "creation_timestamp": {"type": "string", "format": "date-time"},
    "files": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "path": {"type": "string"},
          "size_bytes": {"type": "integer"},
          "checksum_sha256": {"type": "string"},
          "mime_type": {"type": "string"}
        },
        "required": ["path", "size_bytes", "checksum_sha256"]
      }
    }
  },
  "required": ["format_version", "creation_timestamp", "files"]
}
```

## Error Handling

### Export Errors

**File System Errors**:
- Insufficient disk space
- Permission denied for output directory
- Invalid output path

**Data Errors**:
- Database connection failure
- Missing image files
- Corrupted data records

**Processing Errors**:
- JSON serialization failure
- Compression failure
- Checksum calculation failure

### Import Errors

**File Format Errors**:
- Invalid JSON format
- Schema validation failure
- Missing required fields

**Data Integrity Errors**:
- Checksum mismatch
- Missing image files
- Invalid relationships

**Database Errors**:
- Constraint violations
- Transaction failure
- Insufficient storage space

### Error Response Format

```dart
class ExportImportException implements Exception {
  final String message;
  final ErrorCode code;
  final String? filePath;
  final Map<String, dynamic>? details;
  
  const ExportImportException(
    this.message, 
    this.code, 
    [this.filePath, this.details]
  );
}

enum ErrorCode {
  fileNotFound,
  permissionDenied,
  insufficientSpace,
  invalidFormat,
  schemaValidationFailed,
  dataIntegrityError,
  databaseError,
  processingFailed
}
```

## Performance Requirements

### Export Performance
- **Small Collections** (< 100 screenshots): < 5 seconds
- **Medium Collections** (100-1000 screenshots): < 30 seconds
- **Large Collections** (1000-10000 screenshots): < 5 minutes
- **Memory Usage**: < 256 MB during export

### Import Performance
- **Small Imports** (< 100 screenshots): < 10 seconds
- **Medium Imports** (100-1000 screenshots): < 2 minutes
- **Large Imports** (1000-10000 screenshots): < 15 minutes
- **Memory Usage**: < 512 MB during import

## Security Considerations

### Data Protection
- No sensitive data included in exports
- Image paths sanitized for privacy
- Optional encryption for sensitive exports

### File Integrity
- SHA-256 checksums for all exported data
- Digital signatures for verified exports
- Tamper detection during import

### Access Control
- Export/import operations require user authentication
- File system permissions respected
- Audit logging for all operations

## Testing Requirements

### Export Testing
- Schema validation for all export types
- Large dataset performance testing
- Error condition handling
- File integrity verification

### Import Testing
- Backward compatibility with older export versions
- Conflict resolution strategy validation
- Error recovery testing
- Data integrity verification

### Integration Testing
- Round-trip export/import consistency
- Cross-platform compatibility
- Performance benchmarking
- Memory usage monitoring

## Version Compatibility

### Export Format Versioning
- Semantic versioning (MAJOR.MINOR.PATCH)
- Backward compatibility for MINOR versions
- Migration tools for MAJOR version changes

### Supported Versions
- **Current Version**: 1.0.0
- **Minimum Supported Import Version**: 1.0.0
- **Maximum Forward Compatibility**: 1.x.x

### Migration Strategy
- Automatic format upgrades during import
- Warning messages for version mismatches
- Fallback to compatible subset for newer formats
