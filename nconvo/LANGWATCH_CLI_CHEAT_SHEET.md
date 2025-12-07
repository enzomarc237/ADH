# LangWatch CLI Commands Cheat Sheet

## Installation
```bash
npm install -g @langwatch/cli
```

## Authentication
```bash
# Set API key
export LANGWATCH_API_KEY=your_api_key

# Test connection
langwatch auth test
```

## Prompt Management
```bash
# Create new prompt
langwatch prompt create <name>

# List all prompts
langwatch prompt list

# Get prompt details
langwatch prompt get <name>

# Update prompt
langwatch prompt update <name> --description "New description"

# Delete prompt
langwatch prompt delete <name>

# List all versions
langwatch prompt get <name> --all-versions
```

## Registry Management
```bash
# Sync all prompts
langwatch prompt sync

# Sync specific prompt
langwatch prompt sync --name <name>

# Register prompt manually
langwatch prompt register <name>

# Unregister prompt
langwatch prompt unregister <name>

# Check status
langwatch prompt status
```

## Testing
```bash
# Test template compilation
langwatch prompt get <name> --test

# Test with sample data
langwatch prompt test <name> --vars '{"key": "value"}'
```