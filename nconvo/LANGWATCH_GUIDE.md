# LangWatch Prompt Management Guide

This guide covers comprehensive prompt management using LangWatch for your AI agent project.

## Table of Contents

1. [Setup and Configuration](#setup-and-configuration)
2. [Creating Prompts with CLI](#creating-prompts-with-cli)
3. [Prompt YAML Structure](#prompt-yaml-structure)
4. [Variables and Template Compilation](#variables-and-template-compilation)
5. [Registry Management](#registry-management)
6. [Using Prompts in Code](#using-prompts-in-code)
7. [Best Practices](#best-practices)
8. [Examples](#examples)

## Setup and Configuration

### 1. Install LangWatch CLI

```bash
npm install -g @langwatch/cli
# or
npx @langwatch/cli
```

### 2. Configure Environment Variables

Create or update your `.env` file:

```env
# LangWatch API
LANGWATCH_API_KEY=your_langwatch_api_key_here

# LLM Provider (OpenRouter example)
OPENROUTER_API_KEY=your_openrouter_api_key_here
```

### 3. Verify Installation

```bash
langwatch auth test
```

## Creating Prompts with CLI

### Basic Prompt Creation

```bash
# Create a new prompt
langwatch prompt create my-agent

# List all prompts
langwatch prompt list

# View prompt details
langwatch prompt get my-agent
```

### Prompt Management

```bash
# Update an existing prompt
langwatch prompt update my-agent --description "Updated description"

# Delete a prompt
langwatch prompt delete my-agent

# List all versions of a prompt
langwatch prompt get my-agent --all-versions
```

## Prompt YAML Structure

### Basic Structure

```yaml
# prompts/my-prompt.yaml
model: gpt-4o
temperature: 0.7
maxTokens: 2000

messages:
  - role: system
    content: |
      You are a helpful assistant.

  - role: user
    content: |
      {{user_question}}

  - role: assistant
    content: |
      {{assistant_response}}
```

### Advanced Structure with Functions

```yaml
model: gpt-4o
temperature: 0.5

messages:
  - role: system
    content: |
      You are an AI agent with access to tools.

functions:
  - name: search_knowledge_base
    description: Search the knowledge base
    parameters:
      type: object
      properties:
        query:
          type: string
          description: Search query
        filters:
          type: object
          properties:
            category:
              type: string
          required: ["query"]
```

## Variables and Template Compilation

### Simple Variables

```yaml
messages:
  - role: system
    content: |
      You are {{agent_name}}.

  - role: user
    content: |
      {{user_input}}
```

### Array Variables with Each Loops

```yaml
messages:
  - role: user
    content: |
      Documents:
      {{#each documents as |doc|}}
      Document {{@index + 1}}:
      {{doc.content}}

      ---
      {{/each}}

      Question: {{question}}
```

### Conditional Variables

```yaml
messages:
  - role: system
    content: |
      {{#if is_urgent}}
      URGENT: Handle this request with priority.
      {{/if}}
      You are a helpful assistant.
```

## Registry Management

### Syncing Prompts

```bash
# Sync all local prompts to LangWatch
langwatch prompt sync

# Sync specific prompt
langwatch prompt sync --name my-agent

# Check sync status
langwatch prompt status
```

### Registry File Structure

The `prompts.json` file tracks all prompts:

```json
{
  "prompts": [
    {
      "name": "my-agent",
      "path": "prompts/my-agent.yaml",
      "version": 1
    }
  ]
}
```

### Manual Registry Management

```bash
# Register a prompt manually
langwatch prompt register my-agent

# Unregister a prompt
langwatch prompt unregister my-agent
```

## Using Prompts in Code

### Basic Usage

```typescript
import { LangWatch } from "@langwatch/sdk";

const langwatch = new LangWatch({
  apiKey: process.env.LANGWATCH_API_KEY
});

// Fetch a prompt
const prompt = await langwatch.prompts.get("my-agent");

// Compile with variables
const compiledPrompt = {
  ...prompt,
  messages: prompt.messages.map(msg => ({
    ...msg,
    content: msg.content.replace("{{variable}}", "value")
  }))
};
```

### Advanced Usage with Helper Functions

```typescript
import { loadPrompt, compilePrompt, AIAgent } from "./advanced-prompts";

// Load and compile prompt
const prompt = await loadPrompt("my-agent");
const compiled = compilePrompt(prompt, {
  agent_name: "My Bot",
  user_input: "Hello!"
});

// Use agent class
const agent = new AIAgent("my-agent");
const result = await agent.process({
  agent_name: "Customer Support Bot",
  domain: "e-commerce"
});
```

## Best Practices

### 1. Prompt Organization

```
prompts/
├── agents/
│   ├── customer-support.yaml
│   ├── sales-assistant.yaml
│   └── technical-support.yaml
├── tools/
│   ├── search.yaml
│   ├── classification.yaml
│   └── summarization.yaml
└── system/
    ├── intro.yaml
    └── outro.yaml
```

### 2. Version Control

- Always version your prompts
- Use descriptive names
- Document changes in prompt descriptions
- Test prompts before syncing

### 3. Variable Naming

- Use clear, descriptive variable names
- Avoid special characters
- Use camelCase or snake_case consistently
- Document required vs optional variables

### 4. Testing

- Test prompts locally before syncing
- Use scenario testing for complex flows
- Validate variable compilation
- Check for template errors

## Examples

### Example 1: Customer Support Agent

```yaml
# prompts/agents/customer-support.yaml
model: gpt-4o
temperature: 0.5

messages:
  - role: system
    content: |
      You are {{agent_name}}, a customer support agent.

      # Guidelines
      - Be empathetic and helpful
      - Address customer concerns directly
      - Provide clear solutions
      - Escalate complex issues

  - role: user
    content: |
      Customer sentiment: {{sentiment}}
      Customer message: {{customer_message}}

      Respond:
```

Usage:
```typescript
const supportAgent = new AIAgent("customer-support");
const response = await supportAgent.process({
  agent_name: "Support Bot",
  sentiment: "frustrated",
  customer_message: "My order hasn't arrived yet!"
});
```

### Example 2: Document Search Agent

```yaml
# prompts/tools/search.yaml
model: gpt-4o
temperature: 0.3

messages:
  - role: system
    content: |
      You are a document search assistant.
      Answer questions based ONLY on the provided documents.

  - role: user
    content: |
      Context:
      {{#each documents as |doc|}}
      {{doc.title}}:
      {{doc.content}}

      ---
      {{/each}}

      Question: {{question}}

      Answer:
```

Usage:
```typescript
const searchAgent = new AIAgent("search");
const results = await searchAgent.process({
  question: "What are the system requirements?",
  documents: [
    { title: "Requirements", content: "The system requires..." },
    { title: "Installation", content: "To install the system..." }
  ]
});
```

### Example 3: Multi-Turn Conversation

```yaml
# prompts/agents/conversation.yaml
model: gpt-4o
temperature: 0.7

messages:
  - role: system
    content: |
      You are {{agent_name}} in {{domain}}.

  - role: user
    content: |
      {{user_message}}

  - role: assistant
    content: |
      {{assistant_response}}
```

Usage:
```typescript
const conversation = new AIAgent("conversation");

// Turn 1
let response1 = await conversation.process({
  agent_name: "Sales Bot",
  domain: "e-commerce",
  user_message: "I'm looking for a new laptop"
});

// Turn 2 (with memory)
let response2 = await conversation.process({
  agent_name: "Sales Bot",
  domain: "e-commerce",
  user_message: "What about gaming laptops?",
  assistant_response: response1
});
```

## Troubleshooting

### Common Issues

1. **Prompt not found**: Check prompt registry and sync status
2. **Variable compilation errors**: Verify variable names and types
3. **Template syntax errors**: Check Handlebars syntax
4. **API errors**: Verify API key and network connection

### Debug Commands

```bash
# Check prompt registry
langwatch prompt list --verbose

# Test template compilation
langwatch prompt get my-agent --test

# Check sync status
langwatch prompt status
```

## Resources

- [LangWatch Documentation](https://app.langwatch.ai/)
- [Handlebars Templates](https://handlebarsjs.com/)
- [OpenRouter API](https://openrouter.ai/docs)
- [Mastra Framework](https://mastra.ai/)

---

This guide provides comprehensive coverage of LangWatch prompt management. Refer to the examples in the `src/` directory for practical implementations.