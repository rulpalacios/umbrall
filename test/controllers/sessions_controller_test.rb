require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  def test_there_is_no_separate_sign_in_page
    assert_raises(NameError) { new_session_path }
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

  def test_a_provider_failure_returns_to_the_landing_with_an_error
    OmniAuth.config.mock_auth[:google_oauth2] = :access_denied

    get "/auth/google_oauth2/callback"

    assert_redirected_to root_path(error: "access_denied")
  end
end
