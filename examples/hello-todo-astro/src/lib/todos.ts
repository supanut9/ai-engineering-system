export type Todo = {
  id: string;
  title: string;
  completed: boolean;
  createdAt: string;
};

export type TodoDraft = {
  title: string;
};

export const TODO_TITLE_MAX_LENGTH = 80;

export function normalizeTodoTitle(title: string): string {
  const normalized = title.trim().replace(/\s+/g, " ");

  if (normalized.length === 0) {
    throw new Error("Todo title is required");
  }

  if (normalized.length > TODO_TITLE_MAX_LENGTH) {
    throw new Error(`Todo title must be ${TODO_TITLE_MAX_LENGTH} characters or fewer`);
  }

  return normalized;
}

export function createTodo(
  draft: TodoDraft,
  options: { id?: string; now?: Date } = {},
): Todo {
  const id = options.id ?? createTodoId();
  const now = options.now ?? new Date();

  return {
    id,
    title: normalizeTodoTitle(draft.title),
    completed: false,
    createdAt: now.toISOString(),
  };
}

export function addTodo(todos: readonly Todo[], draft: TodoDraft, id?: string): Todo[] {
  return [createTodo(draft, { id }), ...todos];
}

export function toggleTodo(todos: readonly Todo[], id: string): Todo[] {
  return todos.map((todo) =>
    todo.id === id ? { ...todo, completed: !todo.completed } : todo,
  );
}

export function deleteTodo(todos: readonly Todo[], id: string): Todo[] {
  return todos.filter((todo) => todo.id !== id);
}

export function countActiveTodos(todos: readonly Todo[]): number {
  return todos.filter((todo) => !todo.completed).length;
}

export function serializeTodos(todos: readonly Todo[]): string {
  return JSON.stringify(todos);
}

export function parseTodosJson(value: string | null): Todo[] {
  if (!value) {
    return [];
  }

  const parsed: unknown = JSON.parse(value);
  if (!Array.isArray(parsed)) {
    return [];
  }

  return parsed.filter(isTodo);
}

function isTodo(value: unknown): value is Todo {
  if (!value || typeof value !== "object") {
    return false;
  }

  const candidate = value as Record<string, unknown>;
  return (
    typeof candidate.id === "string" &&
    typeof candidate.title === "string" &&
    typeof candidate.completed === "boolean" &&
    typeof candidate.createdAt === "string"
  );
}

function createTodoId(): string {
  if (typeof crypto !== "undefined" && "randomUUID" in crypto) {
    return crypto.randomUUID();
  }

  return `todo-${Date.now()}-${Math.random().toString(36).slice(2)}`;
}
