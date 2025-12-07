import { scenario } from "langwatch-scenario";
import { createAgent } from "../src/agents/DigitalProductAgent";

/**
 * Scenario tests for the Digital Product Agent
 *
 * These tests validate the agent's capabilities end-to-end using the Agent Testing Pyramid.
 * Each scenario tests a specific feature or workflow.
 */

// Test project initialization
scenario("Agent can initialize a new project", async ({ agent, user, expect }) => {
  // Create the agent
  const digitalAgent = createAgent();

  // Test project initialization
  const result = await digitalAgent.initializeProject("Test Project", "web-application");

  // Validate the result
  expect(result).toBeDefined();
  expect(typeof result).toBe("string");
  expect(result).toContain("LLM");
  expect(result).toContain("Test Project");
});

// Test code generation
scenario("Agent can generate code for features", async ({ agent, user, expect }) => {
  const digitalAgent = createAgent();

  const result = await digitalAgent.generateCode(
    "User registration form",
    "TypeScript",
    ["Email validation", "Password strength check"]
  );

  expect(result).toBeDefined();
  expect(typeof result).toBe("string");
  expect(result).toContain("LLM");
  expect(result).toContain("User registration");
});

// Test code review
scenario("Agent can review code quality", async ({ agent, user, expect }) => {
  const digitalAgent = createAgent();

  const sampleCode = `
    function calculateTotal(items) {
      let total = 0;
      for (let i = 0; i < items.length; i++) {
        total += items[i].price;
      }
      return total;
    }
  `;

  const result = await digitalAgent.reviewCode(sampleCode, "E-commerce calculation");

  expect(result).toBeDefined();
  expect(typeof result).toBe("string");
  expect(result).toContain("LLM");
  expect(result).toContain("calculateTotal");
});

// Test documentation creation
scenario("Agent can create documentation", async ({ agent, user, expect }) => {
  const digitalAgent = createAgent();

  const content = "This is a sample API endpoint that handles user registration.";
  const result = await digitalAgent.createDocumentation(content, "API");

  expect(result).toBeDefined();
  expect(typeof result).toBe("string");
  expect(result).toContain("LLM");
  expect(result).toContain("API");
});

// Test agent capabilities reporting
scenario("Agent reports correct capabilities", async ({ agent, user, expect }) => {
  const digitalAgent = createAgent();

  const capabilities = digitalAgent.getCapabilities();

  expect(capabilities).toBeDefined();
  expect(capabilities.name).toBe("Digital Product Agent");
  expect(capabilities.version).toBe("1.0.0");
  expect(capabilities.capabilities).toContain("Project initialization");
  expect(capabilities.capabilities).toContain("Code generation");
  expect(capabilities.capabilities).toContain("Code review");
  expect(capabilities.capabilities).toContain("Documentation creation");
  expect(capabilities.supportedPrompts).toContain("agent-chatbot");
  expect(capabilities.supportedPrompts).toContain("rag-agent");
  expect(capabilities.supportedPrompts).toContain("classification-agent");
  expect(capabilities.supportedPrompts).toContain("email-response");
});

// Test error handling
scenario("Agent handles errors gracefully", async ({ agent, user, expect }) => {
  const digitalAgent = createAgent();

  // Test with invalid prompt name (this should trigger error handling)
  try {
    await (digitalAgent as any).executeWithPrompt("non-existent-prompt", {}, {
      description: "Test error handling",
      tags: ["error-test"],
    });
  } catch (error) {
    expect(error).toBeDefined();
    expect(error.message).toContain("Prompt");
  }
});

// Test multiple operations workflow
scenario("Agent can handle a complete workflow", async ({ agent, user, expect }) => {
  const digitalAgent = createAgent();

  // Step 1: Initialize project
  const projectResult = await digitalAgent.initializeProject("E-commerce Store", "web-application");
  expect(projectResult).toBeDefined();

  // Step 2: Generate code
  const codeResult = await digitalAgent.generateCode("Shopping cart", "JavaScript", [
    "Add item",
    "Remove item",
    "Calculate total"
  ]);
  expect(codeResult).toBeDefined();

  // Step 3: Review code
  const reviewResult = await digitalAgent.reviewCode(`
    class ShoppingCart {
      constructor() {
        this.items = [];
      }
    }
  `);
  expect(reviewResult).toBeDefined();

  // Step 4: Create documentation
  const docResult = await digitalAgent.createDocumentation(
    "Shopping cart implementation for e-commerce",
    "README"
  );
  expect(docResult).toBeDefined();
});

// Test prompt compilation with variables
scenario("Agent correctly compiles prompts with variables", async ({ agent, user, expect }) => {
  const digitalAgent = createAgent();

  // Test with project initialization (has variables)
  const result = await digitalAgent.initializeProject("Variable Test", "mobile-app");

  // The result should contain the compiled prompt with variables
  expect(result).toContain("Variable Test");
  expect(result).toContain("mobile-app");
});

// Test LangWatch integration
scenario("Agent integrates with LangWatch for monitoring", async ({ agent, user, expect }) => {
  const digitalAgent = createAgent();

  // This scenario tests that LangWatch traces are created
  // In a real scenario, you would check the LangWatch dashboard
  // For now, we test that the agent can be created and called without errors

  const result = await digitalAgent.initializeProject("LangWatch Test", "api-service");
  expect(result).toBeDefined();

  // The agent should have created traces in LangWatch
  // This would be verified in the LangWatch dashboard
});