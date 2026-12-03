module Users
  # Finds or creates the user behind an Apple or Google sign-in.
  # Accounts are matched by provider identity only, never by email.
  class FromOmniauth
    def self.call(auth) = new(auth).call

    def initialize(auth)
      @auth = auth
    end

    def call
      Identity.find_by(provider: @auth.provider, uid: @auth.uid)&.user || create_user
    end

    private
      def create_user
        User.transaction do
          User.create!(name: name, email: @auth.info.email.presence).tap do |user|
            user.identities.create!(provider: @auth.provider, uid: @auth.uid)
          end
        end
      end

      def name
        @auth.info.name.presence || [ @auth.info.first_name, @auth.info.last_name ].compact_blank.join(" ").presence
      end
  end
end
