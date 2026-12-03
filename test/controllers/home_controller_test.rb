require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  def test_root_routes_to_home_show
    assert_recognizes({ controller: "home", action: "show" }, "/")
  end

  def test_shows_the_hero
    get root_path

    assert_response :success
    assert_select "h1", text: /Del ruido\s*a la calma\./
  end

  def test_has_a_descriptive_title
    get root_path

    assert_select "title", "Umbrall · Del ruido a la calma"
  end

  def test_explains_the_three_steps
    get root_path

    assert_select "#como-funciona ol > li", 3
  end

  def test_has_no_sign_in_link_yet
    get root_path

    assert_select "a", text: "Entrar", count: 0
  end
end
