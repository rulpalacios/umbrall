# Umbrall

> El punto exacto donde cruzas del ruido exterior hacia la calma interior.

Umbrall (de *umbral*) es una app web, pensada primero para el celular, que te acompaña a pasar de un momento de ruido a uno de calma. Le dices cómo te sientes y cuánto tiempo tienes, y te propone sesiones guiadas a tu medida.

También conecta a especialistas en salud emocional con sus pacientes: el especialista crea sesiones propias y se las recomienda a quienes acompaña.

## Cómo funciona

El flujo principal tiene cuatro pasos:

1. **Ahora** — entras a la app en el momento en que lo necesitas.
2. **Sentir** — eliges cómo llegas.
3. **Tiempo** — indicas cuánto tiempo tienes.
4. **Opciones** — Umbrall te muestra sesiones que podrían acompañarte.

## Roles

| Rol | Qué hace |
|---|---|
| **Usuario** | Usa Umbrall por su cuenta. Se registra con Apple o Google. |
| **Especialista** | Crea su catálogo de sesiones y las recomienda a sus pacientes. |
| **Paciente** | Es un usuario vinculado a un especialista. Ve las recomendaciones de su especialista junto a las de Umbrall. |

### Especialistas y pacientes

- El especialista **escribe un guion** y la app lo convierte en voz. Los silencios se marcan en el texto, por ejemplo `[pausa 10 s]`.
- El paciente se vincula con un **enlace de invitación** (por ejemplo `umbrall.app/i/fatima-7q2k`).
- La recomendación del especialista aparece primero en *"Esto podría acompañarte"*, con una nota personal.
- El paciente decide si comparte con su especialista **cómo llega y cómo se va** de cada sesión. Es opcional y puede revocarlo cuando quiera.

### Pendientes antes de lanzar

- Verificar la identidad o cédula profesional del especialista antes de activarlo.
- Revisar con un abogado el tratamiento de datos emocionales que se comparten con terceros.
- Elegir proveedor de texto a voz y revisar sus términos de uso comercial.

## Estado

🚧 En etapa inicial. El repositorio tiene la base de Rails. Las funciones descritas arriba son el diseño del producto y todavía no están implementadas.

## Stack

- **Ruby** 4.0 (ver `.ruby-version`) y **Rails** 8.1
- **SQLite** con Solid Cache, Solid Queue y Solid Cable
- **Hotwire** (Turbo y Stimulus) con Importmap y Propshaft
- **Minitest**, Capybara y Selenium para pruebas
- **Kamal** y Thruster para el despliegue (con Docker)
- RuboCop (omakase), Brakeman y bundler-audit para calidad y seguridad

## Desarrollo

```bash
bin/setup        # instala dependencias, prepara la base de datos y levanta el servidor
bin/dev          # levanta el servidor de desarrollo
```

## Pruebas y calidad

```bash
bin/rails test           # pruebas unitarias y de integración
bin/rails test:system    # pruebas de sistema
bin/rubocop              # estilo
bin/brakeman             # análisis de seguridad
bin/bundler-audit        # vulnerabilidades en gems
bin/ci                   # todo lo anterior
```

## Despliegue

Se despliega con [Kamal](https://kamal-deploy.org). La configuración está en `config/deploy.yml` y los secretos en `.kamal/secrets`.

```bash
bin/kamal deploy
```
