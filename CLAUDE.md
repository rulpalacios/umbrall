# Umbrall

Mobile-first web app that guides people from noise to calm with short guided sessions. See README.md.

## Stack
Rails 8.1 · Ruby 4.0 · SQLite (Solid Cache/Queue/Cable) · Hotwire (Turbo + Stimulus) via Importmap · Tailwind CSS v4 (`tailwindcss-rails`) · Minitest · Fly.io.

## Commands
- `bin/dev` — Rails server + Tailwind watcher
- `bin/rails test` / `bin/rails test:system`
- `bin/rubocop`, `bin/brakeman`, `bin/ci`

## How we build
- **Keep it simple.** Build what the current task needs. No speculative options, layers or abstractions "for later".
- **Rule of three.** Duplication is fine twice; abstract on the third occurrence, not before.
- **Simplest tool first.** Views are always `.erb`. Reusable UI starts as a partial in `app/views/components/`.
- **JavaScript means Stimulus.** Add a Stimulus controller only when HTML + Turbo can't do it. No other JS frameworks, no inline `<script>`.
- **RESTful controllers.** Only `index`, `show`, `new`, `create`, `edit`, `update`, `destroy`. Any other action becomes its own resource with its own controller. Details: `.claude/rules/controllers.md`.
- **Domain logic in service objects.** Plain Ruby classes in `app/services/` called with `.call`; controllers and models stay thin. Details: `.claude/rules/domain.md`.
- **Authorization with Pundit.** Who-can-do-what lives in policies (`app/policies/`), never in controllers or views. Authentication (who you are) is the `Authentication` concern.
- **Test-driven.** Red → green → refactor with Minitest for every change: a failing test first, the simplest code to pass, then clean up. Cover the happy path and the relevant edge cases. Tests are plain `def test_` methods, no DSL. Details: the `tdd` skill. Done means `bin/rails test` passes.
- **Language.** Code, comments, docs, tests and commit messages in English. User-facing copy in Spanish (es-MX), warm and brief.

## Design
Tokens live in `@theme` in `app/assets/tailwind/application.css`. UI rules: `.claude/rules/ui.md`. Building reusable UI: the `building-components` skill.
