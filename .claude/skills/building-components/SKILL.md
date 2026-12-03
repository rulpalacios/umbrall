---
name: building-components
description: How to build UI in Umbrall without over-engineering — when to extract a reusable partial (rule of three), how to write it in app/views/components with ERB and Tailwind v4 tokens, and when to add a Stimulus controller. Use it whenever you build or change a view or screen, add a button, card, field, orb, nav or any visual element, notice repeated markup, are asked to make something "reusable" or "a component", or port a screen from the design to Rails — even if nobody says "component".
---

# Building UI in Umbrall

Umbrall has no component library and doesn't want one. The goal is the least machinery that keeps the UI consistent. Two ideas drive every decision here:

- **Rule of three.** Two copies of the same markup are fine. The third copy is the signal that the shape is real and stable enough to name. Abstracting earlier usually guesses wrong about which parts vary, and the abstraction then fights every new use.
- **Simplest tool first.** When you do abstract, start with an ERB partial. Reach for anything heavier only when a partial demonstrably can't do the job.

## Decide what to do

1. **Look for an existing partial** in `app/views/components/`. If one fits, use it. If it almost fits, add the smallest option that covers the new case (one local, not a configuration system).
2. **No partial yet? Count the copies.** Search the views for the same markup:
   ```bash
   grep -rn "btn-pill" app/views
   ```
   - This would be copy 1 or 2 → write it inline with token classes. Done. Don't create a partial "because it will be reused".
   - This would be copy 3 → extract a partial (below) and replace all three copies in the same change.
3. **Does it need behavior?** First try plain HTML and Turbo (links, forms, `button_to`, Turbo Frames, `<details>`, `:checked` + CSS). Add a Stimulus controller only for what those can't do (timers, audio, copy to clipboard, toggling state without a request).

Design-specific styling (the orb gradient, the pill button, the word button…) already exists as `@utility` classes and tokens in `app/assets/tailwind/application.css`. Use them inline; they are not a reason to create a partial.

## Writing a partial

- Path: `app/views/components/_name.html.erb`. Always `.erb`.
- **Strict locals** on the first line, so a misspelled local fails instead of being silently ignored:
  `<%# locals: (label:, href: nil, **options) -%>`
- **Only the locals the three existing uses need.** No variants nobody asked for.
- **Pass `**options` to the root element** and merge classes with `class_names`, so callers can adjust spacing without new locals.
- **Use the right element:** `link_to` to navigate, `button_tag type: "button"` or `button_to` to act. Never a clickable `<div>`.
- **Accessibility lives in the partial:** `aria-hidden` on decoration, `aria-current` on nav, a `<label>` for every field (can be `sr-only`).
- **No business logic.** The partial receives ready data; computation goes in the controller or a helper.

### Example

```erb
<%# app/views/components/_pill.html.erb %>
<%# locals: (label:, href: nil, **options) -%>
<% classes = class_names("btn-pill", options.delete(:class)) %>
<% if href %>
  <%= link_to label, href, class: classes, **options %>
<% else %>
  <%= button_tag label, type: options.delete(:type) || "button", class: classes, **options %>
<% end %>
```

```erb
<%= render "components/pill", label: "Empezar", href: session_path(@session), class: "w-full" %>
```

## Writing a Stimulus controller

- `app/javascript/controllers/name_controller.js`, registered automatically by importmap.
- Keep state in the DOM (`data-*-value`, classes, `aria-*` attributes) so Turbo navigation and caching just work.
- One controller per behavior; compose with several `data-controller` names instead of one controller that does everything.
- Respect `prefers-reduced-motion` for anything animated.

## Testing a partial

Each extracted partial is built test-first (see the `tdd` skill) in `test/views/components/name_test.rb`. Test what matters — the element, the utility class, accessibility attributes — not spacing or visual details.

```ruby
require "test_helper"

class PillComponentTest < ActionView::TestCase
  def test_renders_a_link_when_given_href
    render "components/pill", label: "Empezar", href: "/s/1"

    assert_select "a.btn-pill[href='/s/1']", text: "Empezar"
  end

  def test_renders_a_non_submitting_button_without_href
    render "components/pill", label: "Empezar"

    assert_select "button.btn-pill[type=button]"
  end
end
```

Run `bin/rails test test/views/components` before calling it done.

## Design pieces

These are the pieces the design defines. Build each one inline until its third use, then extract it with the name below so names stay consistent.

| Piece | Partial name | Utility | Notes |
|---|---|---|---|
| Orb | `_orb` | `orb` | Size with `size-14`/`size-16`. `aria-hidden`. Still under reduced motion |
| Breathing background | `_breathing_bg` | — | Absolute layer, 3–4 blurred `orb-*` blobs, `animate-breath` |
| Wordmark | `_wordmark` | `arch` | Arch + "umbrall", weight 500, `tracking-mark` |
| Primary button | `_pill` | `btn-pill` | One per screen |
| Word button | `_word_button` | `word` | Moods, durations, options. List with `role="list"` |
| Text action | `_text_link` | `text-link` | Volver, Salir, Copiar enlace. ≥ 44 px |
| Card | `_card` | `card` | Only for the main recommendation |
| Field | `_field` | `field` | Bottom border; always labeled |
| Tabs | `_tabs` | — | Two centered words, no icons; active one has `aria-current="page"` |

If something isn't in this table or in the design, ask before inventing a new visual pattern — the system is small on purpose.
