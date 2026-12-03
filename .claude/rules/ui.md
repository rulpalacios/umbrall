---
paths:
  - "app/views/**"
  - "app/helpers/**"
  - "app/javascript/controllers/**"
  - "app/assets/tailwind/**"
---

# UI de Umbrall

Principio: **puro, directo, en calma.** Neutros cálidos para todo, pocos pesos, mucho aire.

- **Tokens:** usa solo los de `app/assets/tailwind/application.css` (`bg-ground`, `text-ink-soft`, `text-title`, `rounded-card`…). La paleta por defecto de Tailwind está desactivada. Si falta un valor, agrega el token ahí; nunca valores arbitrarios (`bg-[#…]`, `text-[22px]`).
- **Color:** el acento y los colores `orb-*` son solo para el orbe, el arco y la acción principal. Todo lo demás, neutros.
- **Una sola acción principal por pantalla** (`btn-pill`). Las demás son `word` o `text-link`.
- **Mobile first:** diseña a 390 px y amplía con `sm:`/`md:`. Márgenes de pantalla `px-6`, entre secciones `gap-8`, objetivos táctiles ≥ 48 px (`min-h-12`; acciones de texto ≥ 44 px).
- **Movimiento:** transiciones de 200 ms, nada rebota (no `animate-bounce`, no easing con rebote). Toda animación lleva su versión `motion-reduce:`; con movimiento reducido el orbe queda fijo.
- **Texto en rem** (los tokens ya lo están) para que el WebView escale con Dynamic Type.
- **Piezas repetidas** (orbe, botones, tarjeta, campo, tabs) se usan desde su partial en `app/views/components/`; no copies sus clases a mano. Para crear o cambiar una, usa la skill `building-components`.
- **Accesibilidad:** el orbe y el fondo decorativo llevan `aria-hidden="true"`; los botones son `<button type="button">` o `button_to`, no `<div>` clicables.

Diseño de referencia: https://claude.ai/artifact/Bb6BacpAWxEqsBfUKRcuKk (pantalla *Fundamentos*).
