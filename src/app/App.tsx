// The app's pages: each reads the chat through the client and hands plain data to a screen.
import { useEffect, useState } from "react";
import { Route, Routes, useNavigate, useParams } from "react-router-dom";
import { Button } from "../../components/button/Button.js";
import type { ChatClient } from "../chat/client.js";
import type { ChatSummary, Conversation, Project } from "../chat/types.js";
import { ChatScreen } from "../chat/ui/ChatScreen.js";
import { HomeScreen } from "../chat/ui/HomeScreen.js";
import { PlanScreen } from "../chat/ui/PlanScreen.js";

export type AppProps = {
  client: ChatClient;
  notice?: string;
};

const ACTION_FAILED = "That did not go through. Try again.";

/** Runs a client command and keeps a plain message when it fails. */
function useAction() {
  const [error, setError] = useState<string>();
  async function run(action: () => Promise<void>) {
    setError(undefined);
    try {
      await action();
    } catch {
      setError(ACTION_FAILED);
    }
  }
  return { error, run };
}

function MessagePage({ text }: { text: string }) {
  const navigate = useNavigate();
  return (
    <div className="chat-page">
      <main className="chat-page-body">
        <p>{text}</p>
        <Button label="Back to your chats" onClick={() => navigate("/")} />
      </main>
    </div>
  );
}

function HomePage({ client, notice }: AppProps) {
  const navigate = useNavigate();
  const [lists, setLists] = useState<{ projects: Project[]; chats: ChatSummary[] }>();
  const { error, run } = useAction();

  useEffect(() => {
    let current = true;
    void run(async () => {
      const [projects, chats] = await Promise.all([
        client.listProjects(),
        client.listChats(),
      ]);
      if (current) setLists({ projects, chats });
    });
    return () => {
      current = false;
    };
  }, [client]);

  return (
    <HomeScreen
      projects={lists?.projects ?? []}
      chats={lists?.chats ?? []}
      notice={error ?? notice}
      onStart={(slug) =>
        run(async () => {
          navigate(`/chat/${await client.startChat(slug)}`);
        })
      }
      onOpenChat={(chatId) => navigate(`/chat/${chatId}`)}
    />
  );
}

/** The chat as it is now: `undefined` until the first update, `null` when there is none. */
function useConversation(client: ChatClient, chatId: string) {
  const [chat, setChat] = useState<Conversation | null>();
  useEffect(() => client.follow(chatId, setChat), [client, chatId]);
  return chat;
}

function ChatPage({ client }: { client: ChatClient }) {
  const { chatId = "", view } = useParams();
  const navigate = useNavigate();
  const chat = useConversation(client, chatId);
  const { error, run } = useAction();
  const showsPlan = view === "plan";

  // Keep the newest message, question or milestone in view as it arrives.
  const length = (chat?.entries.length ?? 0) + (chat?.milestones.length ?? 0);
  useEffect(() => {
    const top = showsPlan ? 0 : document.documentElement.scrollHeight;
    window.scrollTo({ top });
  }, [length, showsPlan, chat?.councilIsWorking]);

  if (chat === undefined) return null;
  if (chat === null) return <MessagePage text="This chat is not here any more." />;

  if (showsPlan) {
    return (
      <PlanScreen
        plan={chat.plan}
        editable={chat.stage !== "submitted"}
        error={error}
        onEdit={(edit) => run(() => client.editPlan(chatId, edit))}
        onClose={() => navigate(`/chat/${chatId}`)}
      />
    );
  }
  return (
    <ChatScreen
      chat={chat}
      error={error}
      onBack={() => navigate("/")}
      onReply={(text) => run(() => client.sendReply(chatId, text))}
      onOpenPlan={() => navigate(`/chat/${chatId}/plan`)}
      onSubmit={() => run(() => client.submitPlan(chatId))}
    />
  );
}

export function App({ client, notice }: AppProps) {
  return (
    <Routes>
      <Route path="/" element={<HomePage client={client} notice={notice} />} />
      <Route path="/chat/:chatId/:view?" element={<ChatPage client={client} />} />
      <Route path="*" element={<MessagePage text="There is no page here." />} />
    </Routes>
  );
}
