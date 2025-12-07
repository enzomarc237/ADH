/**
 * Main entry point for your agent.
 */

import { createAgent } from "./agents/DigitalProductAgent";

const main = async () => {
  console.log("🚀 Welcome to nconvo - AI Agent Framework!");

  try {
    // Create the agent
    const agent = createAgent();

    console.log("🤖 Agent initialized successfully!");
    console.log("📋 Agent capabilities:", agent.getCapabilities());

    // Example usage:
    console.log("\n✨ Example usage:");

    // Initialize a project
    console.log("1. Initializing a new project...");
    const projectResult = await agent.initializeProject("My Awesome App", "web-application");
    console.log("Project initialization result:", projectResult);

    // Generate some code
    console.log("\n2. Generating code...");
    const codeResult = await agent.generateCode("User registration form", "TypeScript", [
      "Email validation",
      "Password strength check",
      "Form submission",
    ]);
    console.log("Code generation result:", codeResult);

    // Review code
    console.log("\n3. Reviewing code...");
    const reviewResult = await agent.reviewCode(`
      function calculateTotal(items) {
        let total = 0;
        for (let i = 0; i < items.length; i++) {
          total += items[i].price;
        }
        return total;
      }
    `);
    console.log("Code review result:", reviewResult);

    console.log("\n✅ Agent execution completed successfully!");
  } catch (error) {
    console.error("❌ Error:", error);
  }
};

// Run the main function
main();
