# Nconvo - AI Agent Framework

A production-ready AI agent framework built with Mastra, TypeScript, and LangWatch for creating intelligent digital product assistants.

## 🚀 Quick Start

### Prerequisites

- Node.js (v18+)
- pnpm (v8+)
- LangWatch API Key
- OpenRouter API Key

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd nconvo
```

2. Install dependencies:
```bash
pnpm install
```

3. Set up environment variables:
```bash
cp .env.example .env
# Edit .env with your API keys
```

4. Initialize Mastra:
```bash
pnpx mastra init --default
```

5. Start the development server:
```bash
pnpx mastra dev
```

## 📖 Documentation

### Project Structure

```
nconvo/
├── src/                    # Main application code
├── prompts/               # LangWatch prompt files (YAML)
├── tests/                 # Test files
│   ├── evaluations/       # Jupyter notebooks for component evaluation
│   └── scenarios/         # End-to-end scenario tests
├── .env                   # Environment variables
├── .mcp.json              # MCP server configuration
├── prompts.json           # Prompt registry
└── AGENTS.md              # Agent development guidelines
```

### Creating Agents

1. **Define your agent** in `src/agents/`
2. **Create prompts** in `prompts/` directory
3. **Write scenario tests** in `tests/scenarios/`
4. **Run and test** with `pnpx mastra dev`

### Using LangWatch

We use LangWatch for prompt management and agent monitoring:

```typescript
import { LangWatch } from "@langwatch/sdk";

const langwatch = new LangWatch({
  apiKey: process.env.LANGWATCH_API_KEY
});

// Create a prompt
pnpx langwatch prompt create my-prompt

// Sync prompts to registry
pnpx langwatch prompt sync

// Use in code
const prompt = await langwatch.prompts.get("my-prompt");
```

### Writing Tests

Use the Agent Testing Pyramid:

1. **Unit Tests**: Test deterministic components
2. **Evaluations**: Test probabilistic components with notebooks
3. **Scenarios**: End-to-end tests with Scenario

```typescript
// Example scenario test
import { scenario } from "langwatch-scenario";

scenario("User can create a new project", async ({ agent, user }) => {
  await user.send("I want to create a new project");
  await agent.usesTool("createProject");
  await agent.respondsWith("Project created successfully!");
});
```

## 🛠️ Development

### Adding New Features

1. Write scenario tests first
2. Implement the feature
3. Add evaluations if needed
4. Run tests and validate

### Best Practices

- Always use LangWatch Prompt CLI for prompts
- Write scenario tests for all agent features
- Follow the Agent Testing Pyramid
- Use TypeScript for type safety
- Document your agents in AGENTS.md

## 🤖 Agents

This project implements production-ready AI agents for:
- Digital product creation
- Project management
- Code assistance
- Documentation generation
- And more!

## 📄 License

MIT License - see LICENSE file for details.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## 📞 Support

For support and questions:
- Check the AGENTS.md for development guidelines
- Open an issue on GitHub
- Join our Discord community

---

**Built with ❤️ using Mastra and LangWatch**