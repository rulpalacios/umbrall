require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  def test_contact_email
    assert_equal "palacios.raul02@gmail.com", contact_email
  end
end
