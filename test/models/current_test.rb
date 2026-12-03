require "test_helper"

class CurrentTest < ActiveSupport::TestCase
  def test_user_comes_from_the_current_session
    Current.session = sessions(:raul_phone)

    assert_equal users(:raul), Current.user
  end

  def test_user_is_nil_without_a_session
    Current.session = nil

    assert_nil Current.user
  end
end
