---
paths:
  - "app/views/**"
  - "app/helpers/**"
  - "app/javascript/controllers/**"
  - "app/assets/tailwind/**"
---

# Umbrall UI

Principle: **pure, direct, calm.** Warm neutrals everywhere, few weights, lots of air.

- **Tokens only.** Use the tokens in `app/assets/tailwind/application.css` (`bg-ground`, `text-ink-soft`, `text-title`, `rounded-card`…). Tailwind's default palette is disabled. If a value is missing, add a token there; never arbitrary values (`bg-[#…]`, `text-[22px]`).
- **Color.** `accent` and `orb-*` are only for the orb, the arch and the primary action. Everything else is neutral.
- **One primary action per screen** (`btn-pill`). Secondary actions are `word` or `text-link`.
- **Mobile first.** Design at 390 px, grow with `sm:`/`md:`. Screen padding `px-6`, section gap `gap-8`, touch targets ≥ 48 px (`min-h-12`; text actions ≥ 44 px).
- **Motion.** 200 ms transitions, nothing bounces. Every animation has a `motion-reduce:` fallback; with reduced motion the orb stays still.
- **Text in rem** (the tokens already are) so the WebView scales with Dynamic Type.
- **Reuse.** If a partial exists in `app/views/components/`, use it. If not, write the markup inline; on the third copy, extract a partial with the `building-components` skill.
- **Views are `.erb`. Behavior is Stimulus**, and only when HTML + Turbo can't do it.
- **Accessibility.** Decorative elements get `aria-hidden="true"`; actions are `<button type="button">`, `button_to` or `link_to`, never clickable `<div>`s.

Design reference: https://claude.ai/artifact/Bb6BacpAWxEqsBfUKRcuKk (*Fundamentos* screen).
