require "test_helper"

class UserTest < ActiveSupport::TestCase
  def test_valid_with_a_name_and_email
    user = User.new(name: "Fátima", email: "fatima@example.com")

    assert user.valid?
  end

  def test_valid_without_email_because_providers_may_hide_it
    user = User.new(name: "Fátima", email: nil)

    assert user.valid?
  end

  def test_destroying_a_user_removes_their_identities_and_sessions
    user = users(:raul)

    assert_difference [ "Identity.count", "Session.count" ], -1 do
      user.destroy
    end
  end

  def test_is_not_an_admin_by_default
    refute User.new.admin?
  end
end
