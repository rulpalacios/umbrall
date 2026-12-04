class ApplicationController < ActionController::Base
  include Authentication
  include Pundit::Authorization

  rescue_from Pundit::NotAuthorizedError, with: :not_found

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private
    def pundit_user
      Current.user
    end

    # Pages people aren't allowed to see look like they don't exist.
    def not_found
      render file: Rails.public_path.join("404.html"), status: :not_found, layout: false
    end
end
