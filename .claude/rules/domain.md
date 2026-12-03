---
paths:
  - "app/services/**"
  - "app/policies/**"
  - "app/models/**"
  - "app/controllers/**"
  - "test/services/**"
  - "test/policies/**"
---

# Domain logic and authorization

## Service objects

Business logic that isn't a single model's job lives in a service object: sign-in from a provider, picking recommendations, sending an invitation.

- **Place and name:** `app/services/<namespace>/<verb_or_noun>.rb`, named for what it does: `Users::FromOmniauth`, `Recommend`, `Invitations::Accept`.
- **One public entry point:** `self.call(...)` that builds the object and runs `#call`. Everything else is private.
  ```ruby
  module Users
    class FromOmniauth
      def self.call(auth) = new(auth).call

      def initialize(auth)
        @auth = auth
      end

      def call
        # ...
      end
    end
  end
  ```
- **Return the result** (a record, a value object, a Struct). Raise for programmer errors; for expected failures return something the caller can check (`nil`, an invalid record).
- **No base class** until three services share real behavior (rule of three).
- **Controllers call services; services don't know about controllers** (no `params`, `session`, `cookies`, `redirect_to`). Pass plain values in.
- **Tests:** `test/services/<namespace>/<name>_test.rb`, written first (see the `tdd` skill).
- Simple rules about one record (validations, scopes, small queries) stay in the model. Don't wrap a single `create!` in a service.

## Authorization with Pundit

- Add Pundit with the first rule that depends on who the user is (for example, a specialist can only see their own patients). Being signed in is authentication, not authorization.
- One policy per model in `app/policies/`, inheriting from `ApplicationPolicy`. Deny by default.
- In controllers: `authorize @record` in every action that touches a record, and `policy_scope(Model)` for lists. The current user comes from `Current.user`.
- Views ask the policy (`policy(@record).update?`), never check roles directly.
- Tests: `test/policies/<model>_policy_test.rb` with the allowed and the denied case for each rule.
