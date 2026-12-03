require "test_helper"

class OmniauthFormPostRedirectTest < ActiveSupport::TestCase
  def setup
    downstream = ->(_env) { [ 200, {}, [ "downstream" ] ] }
    @app = Rack::MockRequest.new(OmniauthFormPostRedirect.new(downstream, paths: [ "/auth/apple/callback" ]))
  end

  def test_turns_a_post_callback_into_a_get_with_the_same_params
    response = @app.post("/auth/apple/callback", params: { "code" => "abc", "state" => "xyz" })

    assert_equal 303, response.status
    assert_equal "/auth/apple/callback?code=abc&state=xyz", response.headers["location"]
  end

  def test_keeps_params_that_need_escaping
    response = @app.post("/auth/apple/callback", params: { "user" => '{"name":{"firstName":"Ana"}}' })

    location = response.headers["location"]
    assert_equal({ "user" => '{"name":{"firstName":"Ana"}}' }, Rack::Utils.parse_query(URI(location).query))
  end

  def test_lets_get_callbacks_through
    response = @app.get("/auth/apple/callback?code=abc")

    assert_equal "downstream", response.body
  end

  def test_lets_posts_to_other_paths_through
    response = @app.post("/auth/google_oauth2/callback", params: { "code" => "abc" })

    assert_equal "downstream", response.body
  end
end
