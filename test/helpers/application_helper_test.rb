require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  def test_contact_email
    assert_equal "palacios.raul02@gmail.com", contact_email
  end

  def test_pages_use_the_ground_color_by_default
    assert_equal "bg-ground", page_background_class
    assert_equal "#F6F4F1", page_theme_color
  end

  def test_a_page_can_ask_for_the_mist_color
    content_for :page_theme, "mist"

    assert_equal "bg-mist", page_background_class
    assert_equal "#EFE9F6", page_theme_color
  end

  def test_an_unknown_theme_is_an_error
    content_for :page_theme, "neon"

    assert_raises(KeyError) { page_background_class }
  end
end
