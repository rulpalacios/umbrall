require_relative "../../lib/middleware/omniauth_form_post_redirect"

Rails.application.config.middleware.use OmniauthFormPostRedirect, paths: [ "/auth/apple/callback" ]

Rails.application.config.middleware.use OmniAuth::Builder do
  credentials = Rails.application.credentials

  provider :google_oauth2,
    credentials.dig(:google, :client_id),
    credentials.dig(:google, :client_secret),
    scope: "email,profile",
    prompt: "select_account"

  provider :apple,
    credentials.dig(:apple, :client_id),
    "",
    scope: "email name",
    team_id: credentials.dig(:apple, :team_id),
    key_id: credentials.dig(:apple, :key_id),
    pem: credentials.dig(:apple, :private_key)
end

OmniAuth.config.on_failure = ->(env) do
  path = Rails.application.routes.url_helpers.new_session_path(error: env["omniauth.error.type"])
  [ 302, { "location" => path }, [] ]
end
