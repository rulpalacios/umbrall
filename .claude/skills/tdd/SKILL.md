---
name: tdd
description: Test-driven development for Umbrall with Minitest — red, green, refactor, covering the happy path and edge cases, written as plain `def test_` methods with no DSL. Use it whenever you write or change Ruby code in this app (models, controllers, jobs, mailers, helpers, partials), fix a bug, add a feature or endpoint, or write or review tests — even if the request doesn't mention tests or TDD.
---

# TDD in Umbrall

Every change to the app is driven by a test. The test comes first because it forces you to decide what the code should do before deciding how, and because watching it fail proves the test can actually catch a regression. A test that has never been red might be testing nothing.

## The cycle

Work one behavior at a time. For each one:

1. **Red.** Write one test for the next behavior. Run just that test:
   ```bash
   bin/rails test test/models/mood_test.rb:12
   ```
   Read the failure. It should fail *because the behavior is missing* (wrong value, missing record, unexpected status), not because of a typo or a broken setup. If it fails for the wrong reason, fix the test first. If it passes, the behavior already exists or the test is wrong — find out which before moving on.
2. **Green.** Write the simplest production code that makes it pass. No extra options, branches or abstractions the test doesn't ask for; the next test will ask for them if they're needed.
3. **Refactor.** With the bar green, clean up both the code and the test: names, duplication, clarity. Run the file again after each change.

Then pick the next behavior. Start with the happy path, then add edge cases one test at a time, each through its own red → green.

For a **bug fix**, the first red test reproduces the bug. Only then fix it. That test stays as the regression guard.

## What to cover

Every unit of behavior gets:

- **The happy path** — the normal case the feature exists for.
- **The edge cases that apply to it.** Walk this list and keep only what's relevant; don't write tests for situations that can't happen:
  - missing or blank input (`nil`, `""`, empty array)
  - boundaries: zero, minimum, maximum, one past each (off-by-one)
  - duplicates and uniqueness, including case differences
  - invalid format or type
  - another user's records (authorization), signed-out access
  - empty collections and "no results" states
  - time: time zones, day boundaries, expiry (use `travel_to`)
  - Spanish text: accents and `ñ` survive round-trips

## How tests are written

Plain Ruby methods. No DSL: no `test "..." do`, no `describe`/`it`, no spec-style matchers. Rails generators create `test "..."` blocks; rewrite them as methods.

```ruby
require "test_helper"

class MoodTest < ActiveSupport::TestCase
  def test_valid_with_a_name
    mood = Mood.new(name: "Inquieto")

    assert mood.valid?
  end

  def test_invalid_without_a_name
    mood = Mood.new(name: "")

    refute mood.valid?
    assert_includes mood.errors[:name], "can't be blank"
  end

  def test_name_is_unique_regardless_of_case
    Mood.create!(name: "Cansado")
    mood = Mood.new(name: "cansado")

    refute mood.valid?
  end
end
```

- **Name tests as sentences** in snake_case: `test_redirects_guests_to_sign_in`, not `test_redirect` or `test_1`.
- **One behavior per test.** Several assertions are fine if they describe the same behavior.
- **Arrange, act, assert**, separated by blank lines.
- **Plain assertions:** `assert`, `refute`, `assert_equal expected, actual`, `assert_nil`, `assert_includes`, `assert_difference`, `assert_response`, `assert_redirected_to`, `assert_select`.
- **Fixtures** in `test/fixtures/*.yml`, referenced by name (`moods(:anxious)`). Keep them few and readable; build one-off records inline in the test.
- **Real objects.** Don't mock the app's own models or services. Stub only at external boundaries (text-to-speech provider, HTTP APIs, Apple/Google sign-in) with `Object#stub` or `Minitest::Mock`.

## Which kind of test

| Code | Test file | Base class |
|---|---|---|
| Model / plain Ruby object | `test/models/` | `ActiveSupport::TestCase` |
| Controller action / request | `test/controllers/` | `ActionDispatch::IntegrationTest` |
| Multi-step flow (Ahora → sentir → tiempo → opciones) | `test/integration/` | `ActionDispatch::IntegrationTest` |
| Behavior that needs JavaScript (Stimulus) | `test/system/` | `ApplicationSystemTestCase` |
| Partial in `app/views/components/` | `test/views/components/` | `ActionView::TestCase` |
| Job | `test/jobs/` | `ActiveJob::TestCase` |
| Mailer | `test/mailers/` | `ActionMailer::TestCase` |

Prefer the cheapest test that proves the behavior. System tests are slow; use them only when the behavior depends on JavaScript.

```ruby
class SessionsControllerTest < ActionDispatch::IntegrationTest
  def test_shows_a_session
    get session_path(sessions(:breathing))

    assert_response :success
    assert_select "h1", "Soltar la tensión"
  end

  def test_returns_not_found_for_a_missing_session
    get session_path(id: "missing")

    assert_response :not_found
  end
end
```

## Done means

- Every behavior you added or changed went through red → green → refactor.
- Happy path and the relevant edge cases are covered.
- `bin/rails test` passes in full.
- In your summary, list the behaviors covered, in one line each, so the person can spot a missing case.
