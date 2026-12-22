// The one module the screens reach the chat through (Foreman's D-498). Sample data stands behind it
// now, and Foreman's server side under /api takes its place without a screen changing.
//
// Commands answer only whether they were taken. Every change to a chat, Didi's own included,
// arrives through `follow`, so the screens have one source for what they show.
import type { ChatSummary, Conversation, PlanEdit, Project } from "./types.js";

export interface ChatClient {
  listProjects(): Promise<Project[]>;
  /** Chats that have begun, newest first. */
  listChats(): Promise<ChatSummary[]>;
  /** Starts an empty chat on a project and answers its id. */
  startChat(projectSlug: string): Promise<string>;
  sendReply(chatId: string, text: string): Promise<void>;
  editPlan(chatId: string, edit: PlanEdit): Promise<void>;
  submitPlan(chatId: string): Promise<void>;
  /**
   * Calls `onUpdate` with the chat as it is now and after each change, or with `null` when there is
   * no such chat. Answers a function that stops it.
   */
  follow(chatId: string, onUpdate: (chat: Conversation | null) => void): () => void;
}
