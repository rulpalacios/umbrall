---
name: building-components
description: Cómo crear, cambiar o reutilizar piezas de interfaz en Umbrall (partials de Rails en app/views/components con Tailwind v4). Úsala siempre que vayas a construir una pantalla o vista nueva, agregar un botón, tarjeta, campo, orbe, navegación o cualquier elemento que aparezca en más de un lugar, extraer markup repetido a un partial, o pasar a Rails una pantalla del diseño, aunque no se diga "componente".
---

# Componentes de Umbrall

Umbrall no usa librería de componentes. El sistema tiene tres capas, y cada pieza vive en la más baja que le alcanza:

| Capa | Dónde | Qué guarda |
|---|---|---|
| Token | `@theme` en `app/assets/tailwind/application.css` | Valores: colores, tamaños de texto, radios, sombras, animaciones |
| Utilidad | `@utility` en el mismo archivo | Estilo repetido de una pieza (`btn-pill`, `word`, `card`, `orb`…) |
| Partial | `app/views/components/_nombre.html.erb` | Markup, accesibilidad y variantes |
| Stimulus | `app/javascript/controllers/` | Comportamiento, solo si hace falta |

La razón: si el estilo vive en una utilidad y el markup en un partial, cambiar el diseño es tocar un solo archivo, y las pantallas solo dicen *qué* muestran.

## Antes de crear algo

1. Revisa `app/views/components/` y las `@utility` existentes. Si la pieza ya existe, úsala; si casi sirve, agrégale una variante en vez de crear otra.
2. Busca la pieza en el diseño (pantalla *Fundamentos* del artifact enlazado en `.claude/rules/ui.md`). Si el diseño no la define, pregunta antes de inventarla: el sistema es deliberadamente pequeño.
3. Si necesitas un valor que no está en `@theme`, agrégalo ahí con nombre semántico (`--color-…`, `--text-…`). Nunca valores arbitrarios en la vista: el hook de `.claude/settings.json` los rechaza.

## Catálogo

| Pieza | Partial | Utilidad | Notas |
|---|---|---|---|
| Orbe | `_orb` | `orb` | Tamaño con `size-14`/`size-16`. `aria-hidden`. Se queda fijo con movimiento reducido |
| Fondo que respira | `_breathing_bg` | — | Capa absoluta, 3–4 manchas `orb-*` con blur, `animate-breath` |
| Logo | `_wordmark` | `arch` | Arco + «umbrall» en peso 500, `tracking-mark` |
| Botón principal | `_pill` | `btn-pill` | Uno por pantalla. 52 px, tinta sobre fondo |
| Botón de palabra | `_word_button` | `word` | Estados de ánimo, tiempos, opciones. Lista con `role="list"` |
| Acción de texto | `_text_link` | `text-link` | Volver, Salir, Copiar enlace. ≥ 44 px |
| Tarjeta | `_card` | `card` | Solo para la recomendación principal |
| Campo | `_field` | `field` | Línea inferior; con `label` siempre (puede ser `sr-only`) |
| Navegación | `_tabs` | — | Dos palabras centradas, sin íconos; la activa con `aria-current="page"` |

Mantén esta tabla al día cuando agregues una pieza.

## Cómo escribir un partial

- **Locals estrictos** en la primera línea, para que un local mal escrito falle en vez de ignorarse:
  `<%# locals: (label:, href: nil, variant: :default, **options) -%>`
- **`**options` se pasa al elemento raíz** y las clases se mezclan con `class_names`, para que quien lo usa pueda ajustar márgenes sin reescribir la pieza.
- **Contenido libre con bloque** (`yield`) cuando la pieza envuelve otras (tarjeta); con locals cuando es texto simple (botón).
- **El elemento correcto**: `link_to` si navega, `button_tag type: "button"` o `button_to` si actúa. Nada de `<div>` clicables.
- **Accesibilidad dentro del partial**, no en cada pantalla: `aria-hidden` en lo decorativo, `aria-current` en navegación, `label` en campos, foco visible (ya viene en la capa base).
- **Sin lógica de negocio**: el partial recibe datos ya preparados. Si necesitas calcular algo, hazlo en un helper o en el controlador.

### Ejemplo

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

Uso en una pantalla:

```erb
<%= render "components/pill", label: "Empezar", href: session_path(@session), class: "w-full" %>
```

## Probar la pieza

Cada partial lleva una prueba en `test/views/components/<nombre>_test.rb` que lo renderiza y revisa lo que importa: el elemento correcto, las clases de la utilidad y los atributos de accesibilidad. No pruebes clases de espaciado ni detalles visuales: eso lo cubre el diseño.

```ruby
require "test_helper"

class PillComponentTest < ActionView::TestCase
  test "con href es un enlace" do
    render "components/pill", label: "Empezar", href: "/s/1"
    assert_select "a.btn-pill[href='/s/1']", text: "Empezar"
  end

  test "sin href es un botón que no envía formularios" do
    render "components/pill", label: "Empezar"
    assert_select "button.btn-pill[type=button]"
  end

  test "mezcla clases extra" do
    render "components/pill", label: "Empezar", class: "w-full"
    assert_select ".btn-pill.w-full"
  end
end
```

Corre `bin/rails test test/views/components` antes de dar la pieza por terminada.

## Al terminar

- La pieza está en el catálogo de arriba.
- Las pantallas que tenían ese markup copiado ahora usan el partial.
- Las pruebas pasan y el hook no marcó nada.
