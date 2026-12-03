require "uri"

# Apple returns to the app with a cross-site POST (response_mode=form_post).
# Browsers don't send SameSite=Lax cookies on it, so OmniAuth can't read the
# session to check `state`. Re-issuing it as a GET (a top-level navigation)
# brings the session cookie back without weakening it.
class OmniauthFormPostRedirect
  def initialize(app, paths:)
    @app = app
    @paths = paths
  end

  def call(env)
    request = Rack::Request.new(env)
    return @app.call(env) unless request.post? && @paths.include?(request.path)

    [ 303, { "location" => "#{request.path}?#{URI.encode_www_form(request.POST)}" }, [] ]
  end
end
