// The conversation's thread, kept in memory only: it lasts while the app runs (in the background too),
// and is gone once the app is killed, so a cold start begins a new conversation.
String? _threadId;

String? getThreadId() => _threadId;

void setThreadId(String id) => _threadId = id;

void clearThreadId() => _threadId = null;
