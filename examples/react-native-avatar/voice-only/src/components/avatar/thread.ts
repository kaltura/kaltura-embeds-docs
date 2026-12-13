// The conversation's thread, kept in memory only: it lasts while the app runs (in the background too),
// and is gone once the app is killed, so a cold start begins a new conversation.
let threadId: string | undefined;

export function getThreadId() {
  return threadId;
}

export function setThreadId(id: string) {
  threadId = id;
}

export function clearThreadId() {
  threadId = undefined;
}
