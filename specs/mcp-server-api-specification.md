# MCP Server API Specification

## Document Information
- **Version**: 1.0.0
- **Last Updated**: 2024-11-07
- **Status**: Draft
- **Target Audience**: AI Agents, Developers

## Overview

The Model Context Protocol (MCP) Server provides a standardized HTTP API for AI agents to access design inspiration data from the AI Design Inspiration Hub application.

## Definitions

- **MCP**: Model Context Protocol - An open protocol for AI-application communication
- **Screenshot**: A digital image file containing UI design elements
- **Design Specification**: Extracted metadata including colors, layout, and components
- **API Key**: Authentication token for server access
- **UUID**: Universally Unique Identifier (RFC 4122 format)

## Server Configuration

### Base URL
```
http://localhost:{port}
```

### Default Port
```
8080
```

### Protocol
- HTTP/1.1
- Content-Type: application/json
- Authentication: Bearer token

## Authentication

### Requirements
- All endpoints require API key authentication
- API keys are generated within the application
- Keys must be included in Authorization header

### Header Format
```
Authorization: Bearer {api_key}
```

### Error Response for Invalid Authentication
```json
{
  "error": "Unauthorized",
  "message": "Invalid or missing API key",
  "code": 401
}
```

## API Endpoints

### 1. List Screenshots

**Endpoint**: `POST /mcp/list-screenshots`

**Purpose**: Retrieve paginated list of screenshots with optional filtering

**Request Body Schema**:
```json
{
  "filter": {
    "tags": ["string"],
    "categories": ["string"],
    "title_query": "string",
    "date_from": "ISO8601_datetime",
    "date_to": "ISO8601_datetime"
  },
  "pagination": {
    "limit": "integer",
    "offset": "integer"
  }
}
```

**Request Constraints**:
- `limit`: Must be between 1 and 100 (inclusive)
- `offset`: Must be non-negative integer
- `date_from`/`date_to`: Must be valid ISO 8601 format
- `title_query`: Case-insensitive search across title, description, and design specifications (components, colors, etc.)
- `tags`/`categories`: Exact match (case-sensitive)

**Response Schema**:
```json
{
  "screenshots": [
    {
      "id": "uuid",
      "title": "string|null",
      "description": "string|null",
      "creation_date": "ISO8601_datetime",
      "upload_timestamp": "ISO8601_datetime",
      "source_url": "string|null",
      "tags": ["string"],
      "categories": ["string"],
      "image_path": "string"
    }
  ],
  "total_count": "integer",
  "has_more": "boolean"
}
```

**Example Request**:
```json
{
  "filter": {
    "tags": ["mobile", "login"],
    "categories": ["Authentication"],
    "title_query": "login",
    "date_from": "2024-01-01T00:00:00Z",
    "date_to": "2024-12-31T23:59:59Z"
  },
  "pagination": {
    "limit": 20,
    "offset": 0
  }
}
```

### 2. Get Screenshot Metadata

**Endpoint**: `POST /mcp/get-screenshot-metadata`

**Purpose**: Retrieve detailed metadata for a specific screenshot

**Request Body Schema**:
```json
{
  "screenshot_id": "uuid"
}
```

**Request Constraints**:
- `screenshot_id`: Must be valid UUID format
- Screenshot must exist in database

**Response Schema**:
```json
{
  "id": "uuid",
  "title": "string|null",
  "description": "string|null",
  "image_path": "string",
  "creation_date": "ISO8601_datetime",
  "source_url": "string|null",
  "upload_timestamp": "ISO8601_datetime",
  "tags": ["string"],
  "categories": ["string"],
  "file_size_bytes": "integer",
  "image_dimensions": {
    "width": "integer",
    "height": "integer"
  }
}
```

### 3. Get Design Specifications

**Endpoint**: `POST /mcp/get-design-specifications`

**Purpose**: Retrieve AI-parsable design specifications for a screenshot

**Request Body Schema**:
```json
{
  "screenshot_id": "uuid"
}
```

**Response Schema**:
```json
{
  "id": "uuid",
  "screenshot_id": "uuid",
  "layout_structure": {
    "type": "string",
    "description": "string|null",
    "properties": "object"
  },
  "ui_components": [
    {
      "type": "string",
      "label": "string|null",
      "bounding_box": {
        "x": "number",
        "y": "number",
        "width": "number",
        "height": "number"
      },
      "properties": "object"
    }
  ],
  "color_palette": [
    {
      "hex": "string",
      "role": "string|null",
      "usage_context": "string|null",
      "proportion": "number"
    }
  ],
  "typography": [
    {
      "font_family": "string|null",
      "font_size_px": "number|null",
      "font_weight": "string|number|null",
      "font_style": "string|null",
      "line_height_ratio": "number|null",
      "color_hex": "string|null",
      "sample_text": "string|null",
      "context": "string|null"
    }
  ],
  "general_design_info": "object",
  "analysis_timestamp": "ISO8601_datetime",
  "analysis_engine_version": "string|null"
}
```

## Error Handling

### Standard Error Response Format
```json
{
  "error": "string",
  "message": "string",
  "code": "integer",
  "details": "object|null"
}
```

### Error Codes
- `400`: Bad Request - Invalid request format or parameters
- `401`: Unauthorized - Invalid or missing API key
- `404`: Not Found - Requested resource does not exist
- `500`: Internal Server Error - Server-side processing error

### Error Examples

**Invalid UUID Format**:
```json
{
  "error": "Bad Request",
  "message": "Invalid UUID format for screenshot_id",
  "code": 400,
  "details": {
    "field": "screenshot_id",
    "provided_value": "invalid-uuid"
  }
}
```

**Screenshot Not Found**:
```json
{
  "error": "Not Found",
  "message": "Screenshot with specified ID does not exist",
  "code": 404,
  "details": {
    "screenshot_id": "550e8400-e29b-41d4-a716-446655440000"
  }
}
```

## Data Types

### UUID Format
- Must conform to RFC 4122
- Example: `550e8400-e29b-41d4-a716-446655440000`

### ISO8601 DateTime Format
- Must include timezone information
- Example: `2024-11-07T02:18:16.662+01:00`

### Hex Color Format
- Must be 6-character hexadecimal
- Must include hash prefix
- Example: `#FF5733`

## Rate Limiting

### Constraints
- Maximum 100 requests per minute per API key
- Maximum 10 concurrent connections per API key

### Rate Limit Headers
```
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 95
X-RateLimit-Reset: 1699315096
```

## Security Requirements

### Network Security
- Server binds only to localhost (127.0.0.1)
- No external network access permitted
- HTTPS not required for localhost connections

### API Key Management
- Keys are 32-character alphanumeric strings
- Keys are stored locally using platform secure storage
- Keys can be revoked and regenerated within application

## Implementation Notes

### Server Framework
- Built using Dart Shelf framework
- Runs as embedded HTTP server within Flutter application
- Lifecycle managed by application state

### Data Persistence
- All data stored in local SQLite database
- No cloud synchronization
- Data remains on user's local machine

## Compliance

### MCP Protocol Compliance
- Implements MCP specification version 1.0
- Provides standardized tool interface for AI agents
- Maintains backward compatibility with MCP clients
