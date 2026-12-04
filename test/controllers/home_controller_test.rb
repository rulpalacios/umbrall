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

  def test_header_signs_in_with_google_directly
    get root_path

    assert_select "header form[action='/auth/google_oauth2'][method=post] button", text: "Entrar"
  end

  def test_hero_signs_in_with_google_as_the_single_primary_action
    get root_path

    assert_select ".btn-pill", count: 1
    assert_select "form[action='/auth/google_oauth2'][method=post] button.btn-pill", text: /Continuar con Google/
  end

  def test_sign_in_buttons_skip_turbo_so_the_browser_goes_to_google
    get root_path

    assert_select "form[action='/auth/google_oauth2'][data-turbo=false]", 2
  end

  def test_hero_says_signing_in_accepts_terms_and_privacy
    get root_path

    assert_select "a[href=?]", terms_path, text: "Términos"
    assert_select "a[href=?]", privacy_path, text: "Aviso de privacidad"
  end

  def test_signed_in_people_go_straight_to_now
    sign_in_as users(:raul)

    get root_path

    assert_select "header a[href=?]", now_path, text: "Ahora"
    assert_select "a.btn-pill[href=?]", now_path, text: "Empezar ahora"
    assert_select "form[action='/auth/google_oauth2']", count: 0
  end

  def test_explains_a_failed_sign_in
    get root_path(error: "access_denied")

    assert_select "[role=alert]", text: /No pudimos/
  end

  def test_shows_no_error_by_default
    get root_path

    assert_select "[role=alert]", count: 0
  end

  def test_paints_the_browser_bars_with_the_hero_color
    get root_path

    assert_select "html.bg-mist"
  end

  def test_texts_appear_as_they_come_into_view
    get root_path

    assert_select "[data-controller~=reveal]" do
      assert_select "h1.reveal[data-reveal-target=item]"
      assert_select "#como-funciona li.reveal[data-reveal-target=item]", 3
    end
  end
end
