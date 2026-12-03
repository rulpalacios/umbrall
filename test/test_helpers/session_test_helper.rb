module SessionTestHelper
  def sign_in_as(user)
    Current.session = user.sessions.create!

    ActionDispatch::TestRequest.create.cookie_jar.tap do |cookie_jar|
      cookie_jar.signed[:session_id] = Current.session.id
      cookies["session_id"] = cookie_jar[:session_id]
    end
  end

  def mock_omniauth(provider, uid:, name: nil, email: nil, first_name: nil, last_name: nil)
    OmniAuth.config.mock_auth[provider] = OmniAuth::AuthHash.new(
      provider: provider.to_s,
      uid: uid,
      info: { name: name, email: email, first_name: first_name, last_name: last_name }
    )
  end
end

OmniAuth.config.test_mode = true

ActiveSupport.on_load(:action_dispatch_integration_test) do
  include SessionTestHelper

  teardown { OmniAuth.config.mock_auth.clear }
end
