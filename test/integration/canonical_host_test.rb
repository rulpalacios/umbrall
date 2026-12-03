require "test_helper"

class CanonicalHostTest < ActionDispatch::IntegrationTest
  def test_redirects_the_apex_domain_to_www_keeping_path_and_query
    host! "umbrall.app"

    get "/privacidad?ref=correo"

    assert_response :moved_permanently
    assert_redirected_to "https://www.umbrall.app/privacidad?ref=correo"
  end

  def test_redirects_the_apex_home_page
    host! "umbrall.app"

    get "/"

    assert_redirected_to "https://www.umbrall.app/"
  end

  def test_does_not_redirect_the_www_domain
    host! "www.umbrall.app"

    get "/"

    assert_response :success
  end
end
