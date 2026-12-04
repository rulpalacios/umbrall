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

  def test_header_links_to_sign_in
    get root_path

    assert_select "header a[href=?]", new_session_path, text: "Entrar"
  end

  def test_hero_has_a_single_primary_action_to_start
    get root_path

    assert_select "a.btn-pill", count: 1
    assert_select "a.btn-pill[href=?]", new_session_path, text: "Empezar ahora"
  end

  def test_paints_the_browser_bars_with_the_hero_color
    get root_path

    assert_select "html.bg-mist"
  end
end
