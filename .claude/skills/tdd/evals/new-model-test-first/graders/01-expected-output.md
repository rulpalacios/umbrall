---
type: llm
focus: trace
weight: 1
---

The result matches this description: Writes test/models/mood_test.rb before the model code and runs it red, then implements the model and migration and runs it green. Tests are plain def test_ methods (no test "..." blocks or spec DSL) and cover the happy path plus blank name and duplicate name (including different case).
