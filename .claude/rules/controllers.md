---
paths:
  - "app/controllers/**"
  - "config/routes.rb"
  - "test/controllers/**"
---

# Controllers and routes

**RESTful only.** A controller's public methods are limited to the seven standard actions: `index`, `show`, `new`, `create`, `edit`, `update`, `destroy`. No custom actions (`publish`, `complete`, `home`, `privacy`…).

**Need another action? It's another resource.** Name the thing the action creates, changes or removes, and give it its own controller with standard actions:

| Instead of | Use |
|---|---|
| `SessionsController#complete` | `Sessions::CompletionsController#create` |
| `InvitationsController#accept` | `Invitations::AcceptancesController#create` |
| `UsersController#deactivate` | `Users::DeactivationsController#create` (and `#destroy` to undo) |
| `PagesController#privacy` | `PrivacyController#show` |

**One controller per resource**, including static pages: each page is a singular resource with `show`.

**Routes use `resources` / `resource` with `only:`**, never `get "path", to: "controller#action"` for app actions (exceptions: health check, PWA files, redirects, and the OAuth callback `auth/:provider/callback`, whose path the provider dictates; it still routes to a standard action, `sessions#create`). Keep user-facing paths in Spanish with `path:` and helpers in English:

```ruby
root "home#show"
resource :privacy, only: :show, path: "privacidad", controller: "privacy"

resources :sessions, only: %i[ index show ] do
  resource :completion, only: :create, module: :sessions
end
```

**Thin controllers:** find, authorize, call the model, respond. Helper methods go below `private`.

**Tests:** each controller gets `test/controllers/<name>_controller_test.rb` (see the `tdd` skill).
