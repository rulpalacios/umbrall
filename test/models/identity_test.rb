require "test_helper"

class IdentityTest < ActiveSupport::TestCase
  def test_valid_with_provider_and_uid
    identity = users(:raul).identities.new(provider: "apple", uid: "apple-raul")

    assert identity.valid?
  end

  def test_invalid_without_provider
    identity = users(:raul).identities.new(provider: "", uid: "apple-raul")

    refute identity.valid?
  end

  def test_invalid_without_uid
    identity = users(:raul).identities.new(provider: "apple", uid: "")

    refute identity.valid?
  end

  def test_uid_is_unique_per_provider
    identity = users(:brenda).identities.new(provider: "google_oauth2", uid: "google-raul")

    refute identity.valid?
  end

  def test_same_uid_is_allowed_on_another_provider
    identity = users(:brenda).identities.new(provider: "apple", uid: "google-raul")

    assert identity.valid?
  end
end
