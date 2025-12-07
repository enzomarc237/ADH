import { LangWatch } from "@langwatch/sdk";

// Initialize LangWatch
const langwatch = new LangWatch({
  apiKey: process.env.LANGWATCH_API_KEY
});

/**
 * Fetch a prompt from the registry
 */
export async function getPrompt(promptName: string) {
  try {
    const prompt = await langwatch.prompts.get(promptName);
    return prompt;
  } catch (error) {
    console.error(`Failed to fetch prompt ${promptName}:`, error);
    throw error;
  }
}

/**
 * Compile a prompt with variables
 */
export function compilePrompt(prompt: any, variables: Record<string, any>) {
  // LangWatch automatically compiles templates with variables
  return prompt; // The prompt object already contains compiled content
}

/**
 * Example: Using the agent chatbot prompt
 */
export async function createAgentChatbotPrompt(
  agentName: string,
  domain: string
) {
  const prompt = await getPrompt("agent-chatbot");

  // Compile with variables
  const compiledPrompt = {
    ...prompt,
    messages: prompt.messages.map(msg => ({
      ...msg,
      content: msg.content
        .replace("{{agent_name}}", agentName)
        .replace("{{domain}}", domain)
    }))
  };

  return compiledPrompt;
}

/**
 * Example: Using the RAG agent prompt
 */
export async function createRagPrompt(
  question: string,
  documents: Array<{content: string}>
) {
  const prompt = await getPrompt("rag-agent");

  // Compile with variables
  const compiledPrompt = {
    ...prompt,
    messages: prompt.messages.map(msg => ({
      ...msg,
      content: msg.content
        .replace("{{question}}", question)
        .replace("{{#each documents as |doc|}}Document {{@index + 1}}:\n{{doc.content}}\n---\n{{/each}}",
          documents.map((doc, index) =>
            `Document ${index + 1}:\n${doc.content}\n---\n`
          ).join("")
        )
    }))
  };

  return compiledPrompt;
}

/**
 * Example: Using the classification agent prompt
 */
export async function createClassificationPrompt(
  userInput: string,
  categories: string[]
) {
  const prompt = await getPrompt("classification-agent");

  // Compile with variables
  const compiledPrompt = {
    ...prompt,
    messages: prompt.messages.map(msg => ({
      ...msg,
      content: msg.content
        .replace("{{user_input}}", userInput)
        .replace("{{#each categories}}{{this}}{{#unless @last}}, {{/unless}}{{/each}}",
          categories.join(", ")
        )
    }))
  };

  return compiledPrompt;
}

/**
 * Example: Using the prompt with OpenRouter API
 */
export async function callLLMWithPrompt(promptName: string, variables: Record<string, any>) {
  // Get the prompt
  const prompt = await getPrompt(promptName);

  // Compile variables
  let compiledMessages = prompt.messages;
  for (const [key, value] of Object.entries(variables)) {
    compiledMessages = compiledMessages.map(msg => ({
      ...msg,
      content: msg.content.replace(new RegExp(`{{${key}}}`, 'g'), String(value))
    }));
  }

  // Make API call
  const response = await fetch("https://openrouter.ai/api/v1/chat/completions", {
    method: "POST",
    headers: {
      "Authorization": `Bearer ${process.env.OPENROUTER_API_KEY}`,
      "Content-Type": "application/json"
    },
    body: JSON.stringify({
      model: prompt.model,
      messages: compiledMessages,
      temperature: prompt.temperature,
      max_tokens: prompt.maxTokens
    })
  });

  const data = await response.json();
  return data.choices[0].message.content;
}

// Usage examples:
/*
async function main() {
  // Example 1: Agent chatbot
  const agentPrompt = await createAgentChatbotPrompt(
    "NConvo Agent",
    "AI conversation management"
  );
  console.log("Agent Prompt:", agentPrompt);

  // Example 2: RAG with documents
  const ragPrompt = await createRagPrompt(
    "How does the system handle user authentication?",
    [
      { content: "The system uses OAuth 2.0 for authentication..." },
      { content: "User sessions are managed through JWT tokens..." }
    ]
  );
  console.log("RAG Prompt:", ragPrompt);

  // Example 3: Direct API call
  const response = await callLLMWithPrompt("agent-chatbot", {
    agent_name: "My AI Assistant",
    domain: "customer support"
  });
  console.log("LLM Response:", response);
}
*/