/**
 * Advanced prompt management with error handling and caching
 */

// Cache for loaded prompts
const promptCache = new Map<string, any>();

/**
 * Load and cache a prompt from local files
 */
export async function loadPrompt(promptName: string): Promise<any> {
  // Return cached version if available
  if (promptCache.has(promptName)) {
    return promptCache.get(promptName);
  }

  try {
    // For now, return a simple prompt structure
    // In a real implementation, this would load from LangWatch
    const prompt = {
      model: "gpt-4o",
      temperature: 0.7,
      messages: [
        {
          role: "system",
          content: "You are a helpful AI assistant."
        },
        {
          role: "user",
          content: `{{user_input}}`
        }
      ]
    };

    // Cache the prompt
    promptCache.set(promptName, prompt);

    return prompt;
  } catch (error) {
    console.error(`Failed to load prompt "${promptName}":`, error);
    throw new Error(`Prompt "${promptName}" not found or failed to load`);
  }
}

/**
 * Compile template with Handlebars-style variables
 */
export function compileTemplate(template: string, variables: Record<string, any>): string {
  let compiled = template;

  // Handle simple variable replacement
  for (const [key, value] of Object.entries(variables)) {
    const regex = new RegExp(`{{${key}}}`, 'g');
    compiled = compiled.replace(regex, String(value));
  }

  // Handle each loops for arrays
  const eachRegex = /{{#each (\w+) as \|(\w+)\|}}([\s\S]*?){{\/each}}/g;
  compiled = compiled.replace(eachRegex, (match, arrayName, itemName, content) => {
    const array = variables[arrayName];
    if (!Array.isArray(array)) return '';

    return array.map((item, index) => {
      let itemContent = content
        .replace(new RegExp(`{{${itemName}}}`, 'g'), String(item))
        .replace(new RegExp(`{{@index}}`, 'g'), String(index))
        .replace(new RegExp(`{{@index\\s*\\+\\s*1}}`, 'g'), String(index + 1));

      // Handle @last helper
      if (itemContent.includes('{{@last}}')) {
        itemContent = itemContent.replace(/{{@last}}/g, String(index === array.length - 1));
      }

      return itemContent;
    }).join('');
  });

  return compiled;
}

/**
 * Compile complete prompt with all messages
 */
export function compilePrompt(prompt: any, variables: Record<string, any>): any {
  const compiledPrompt = { ...prompt };

  if (prompt.messages) {
    compiledPrompt.messages = prompt.messages.map((msg: any) => ({
      ...msg,
      content: compileTemplate(msg.content, variables)
    }));
  }

  return compiledPrompt;
}

/**
 * Execute a prompt with variables
 */
export async function executePrompt(
  promptName: string,
  variables: Record<string, any>
): Promise<any> {
  // Load the prompt
  const prompt = await loadPrompt(promptName);

  // Compile with variables
  const compiledPrompt = compilePrompt(prompt, variables);

  return compiledPrompt;
}

/**
 * Validate that all required variables are provided
 */
export function validateVariables(prompt: any, variables: Record<string, any>): string[] {
  const errors: string[] = [];

  // Extract required variables from template
  const variableRegex = /{{(\w+)}}/g;
  let match;

  while ((match = variableRegex.exec(prompt.messages?.[0]?.content || '')) !== null) {
    const varName = match[1];
    if (!(varName in variables)) {
      errors.push(`Missing required variable: ${varName}`);
    }
  }

  return errors;
}

/**
 * Advanced Prompt Manager class
 */
export class AdvancedPromptManager {
  /**
   * Get a prompt by name
   */
  async getPrompt(promptName: string): Promise<any> {
    return loadPrompt(promptName);
  }

  /**
   * Compile a prompt with variables
   */
  compilePrompt(prompt: any, variables: Record<string, any>): any {
    return compilePrompt(prompt, variables);
  }
}

export type PromptVariables = Record<string, any>;

// Usage examples:
/*
async function main() {
  try {
    const promptManager = new AdvancedPromptManager();

    // Example 1: Load and compile a prompt
    const prompt = await promptManager.getPrompt('agent-chatbot');
    const compiled = promptManager.compilePrompt(prompt, {
      agent_name: 'Customer Support Bot',
      domain: 'e-commerce'
    });
    console.log('Compiled prompt:', compiled);

  } catch (error) {
    console.error('Error:', error);
  }
}
*/