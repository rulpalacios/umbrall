require "test_helper"

class PrivacyControllerTest < ActionDispatch::IntegrationTest
  def test_routes_the_spanish_path_to_show
    assert_recognizes({ controller: "privacy", action: "show" }, "/privacidad")
    assert_equal "/privacidad", privacy_path
  end

  def test_shows_the_privacy_notice
    get privacy_path

    assert_response :success
    assert_select "title", "Aviso de privacidad · Umbrall"
    assert_select "h1", "Aviso de privacidad"
    assert_select "h2", text: "Sobre cómo te sientes"
  end
end
