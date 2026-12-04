class UserPolicy < ApplicationPolicy
  def index? = admin?

  class Scope < ApplicationPolicy::Scope
    def resolve
      user&.admin? ? scope.all : scope.none
    end
  end

  private
    def admin? = user.present? && user.admin?
end
