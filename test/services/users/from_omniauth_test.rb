require "test_helper"

module Users
  class FromOmniauthTest < ActiveSupport::TestCase
    def test_creates_a_user_and_identity_on_first_sign_in
      auth = auth_hash(provider: "google_oauth2", uid: "google-new", name: "Fátima Núñez", email: "fatima@example.com")

      user = nil
      assert_difference [ "User.count", "Identity.count" ], 1 do
        user = FromOmniauth.call(auth)
      end

      assert_equal "Fátima Núñez", user.name
      assert_equal "fatima@example.com", user.email
      assert_equal [ [ "google_oauth2", "google-new" ] ], user.identities.pluck(:provider, :uid)
    end

    def test_returns_the_existing_user_for_a_known_identity
      auth = auth_hash(provider: "google_oauth2", uid: "google-raul", name: "Raúl", email: "raul@example.com")

      user = nil
      assert_no_difference [ "User.count", "Identity.count" ] do
        user = FromOmniauth.call(auth)
      end

      assert_equal users(:raul), user
    end

    def test_keeps_the_name_when_apple_sends_none_on_later_sign_ins
      auth = auth_hash(provider: "apple", uid: "apple-brenda", name: nil, email: nil)

      user = FromOmniauth.call(auth)

      assert_equal "Brenda", user.reload.name
    end

    def test_builds_the_name_from_first_and_last_name
      auth = auth_hash(provider: "apple", uid: "apple-new", name: nil, first_name: "Ana", last_name: "López", email: "ana@privaterelay.appleid.com")

      user = FromOmniauth.call(auth)

      assert_equal "Ana López", user.name
    end

    def test_allows_a_missing_name_and_email
      auth = auth_hash(provider: "apple", uid: "apple-anon", name: nil, email: nil)

      user = FromOmniauth.call(auth)

      assert user.persisted?
      assert_nil user.name
      assert_nil user.email
    end

    def test_same_email_on_another_provider_is_a_separate_account
      auth = auth_hash(provider: "apple", uid: "apple-raul", name: "Raúl", email: "raul@example.com")

      user = FromOmniauth.call(auth)

      refute_equal users(:raul), user
    end

    private
      def auth_hash(provider:, uid:, name:, email:, first_name: nil, last_name: nil)
        OmniAuth::AuthHash.new(
          provider: provider,
          uid: uid,
          info: { name: name, email: email, first_name: first_name, last_name: last_name }
        )
      end
  end
end
