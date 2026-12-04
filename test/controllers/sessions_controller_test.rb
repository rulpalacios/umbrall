require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  def test_new_shows_both_sign_in_options_as_post_forms
    get new_session_path

    assert_response :success
    assert_select "title", "Entrar · Umbrall"
    assert_select "form[action='/auth/apple'][method=post] button", text: /Continuar con Apple/
    assert_select "form[action='/auth/google_oauth2'][method=post] button", text: /Continuar con Google/
  end

  def test_new_links_to_terms_and_privacy
    get new_session_path

    assert_select "a[href=?]", terms_path, text: "Términos"
    assert_select "a[href=?]", privacy_path, text: "Aviso de privacidad"
  end

  def test_new_uses_a_spanish_path
    assert_equal "/sesion/nueva", new_session_path
  end

  def test_new_redirects_a_signed_in_user_to_now
    sign_in_as users(:raul)

    get new_session_path

    assert_redirected_to now_path
  end

  def test_new_explains_a_failed_sign_in
    get new_session_path(error: "access_denied")

    assert_select "[role=alert]", text: /No pudimos/
  end

  def test_new_shows_no_error_by_default
    get new_session_path

    assert_select "[role=alert]", count: 0
  end

  def test_signing_in_with_google_creates_a_session_and_goes_to_now
    mock_omniauth :google_oauth2, uid: "google-new", name: "Fátima", email: "fatima@example.com"

    assert_difference [ "User.count", "Session.count" ], 1 do
      get "/auth/google_oauth2/callback"
    end

    assert_redirected_to now_path
    assert cookies[:session_id].present?
  end

  def test_signing_in_with_apple_reuses_the_existing_account
    mock_omniauth :apple, uid: "apple-brenda"

    assert_no_difference "User.count" do
      get "/auth/apple/callback"
    end

    assert_redirected_to now_path
  end

  def test_after_sign_in_returns_to_the_page_that_asked_for_it
    get now_path(animo: "cansado")
    mock_omniauth :google_oauth2, uid: "google-raul"

    get "/auth/google_oauth2/callback"

    assert_redirected_to now_path(animo: "cansado")
  end

  def test_a_provider_failure_returns_to_sign_in_with_an_error
    OmniAuth.config.mock_auth[:google_oauth2] = :access_denied

    get "/auth/google_oauth2/callback"

    assert_redirected_to new_session_path(error: "access_denied")
  end

  def test_new_paints_the_browser_bars_with_the_page_color
    get new_session_path

    assert_select "html.bg-mist"
  end
end
