import { describe, expect, it } from "vitest";
import {
  addTodo,
  countActiveTodos,
  createTodo,
  deleteTodo,
  normalizeTodoTitle,
  parseTodosJson,
  serializeTodos,
  toggleTodo,
} from "./todos";

describe("todo model", () => {
  it("normalizes todo titles", () => {
    expect(normalizeTodoTitle("  write   docs  ")).toBe("write docs");
  });

  it("rejects blank titles", () => {
    expect(() => normalizeTodoTitle("   ")).toThrow("Todo title is required");
  });

  it("creates a todo with stable test inputs", () => {
    const todo = createTodo(
      { title: "ship astro example" },
      { id: "todo-1", now: new Date("2026-05-29T00:00:00.000Z") },
    );

    expect(todo).toEqual({
      id: "todo-1",
      title: "ship astro example",
      completed: false,
      createdAt: "2026-05-29T00:00:00.000Z",
    });
  });

  it("adds new todos to the front of the list", () => {
    const todos = addTodo([{ id: "todo-1", title: "first", completed: false, createdAt: "now" }], {
      title: "second",
    }, "todo-2");

    expect(todos.map((todo) => todo.id)).toEqual(["todo-2", "todo-1"]);
  });

  it("toggles and deletes todos immutably", () => {
    const todos = [
      { id: "todo-1", title: "first", completed: false, createdAt: "now" },
      { id: "todo-2", title: "second", completed: false, createdAt: "now" },
    ];

    const toggled = toggleTodo(todos, "todo-1");
    expect(toggled[0]?.completed).toBe(true);
    expect(todos[0]?.completed).toBe(false);

    expect(deleteTodo(toggled, "todo-2")).toHaveLength(1);
  });

  it("counts active todos", () => {
    expect(
      countActiveTodos([
        { id: "todo-1", title: "first", completed: false, createdAt: "now" },
        { id: "todo-2", title: "second", completed: true, createdAt: "now" },
      ]),
    ).toBe(1);
  });

  it("round-trips persisted todos and ignores invalid entries", () => {
    const valid = { id: "todo-1", title: "first", completed: false, createdAt: "now" };
    const serialized = JSON.stringify([valid, { id: "bad" }]);

    expect(parseTodosJson(serialized)).toEqual([valid]);
    expect(parseTodosJson(serializeTodos([valid]))).toEqual([valid]);
    expect(parseTodosJson(null)).toEqual([]);
  });
});
