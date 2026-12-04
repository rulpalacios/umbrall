require "test_helper"

class UserPolicyTest < ActiveSupport::TestCase
  def test_admins_can_list_users
    assert UserPolicy.new(users(:raul), User).index?
  end

  def test_other_users_cannot_list_users
    refute UserPolicy.new(users(:brenda), User).index?
  end

  def test_guests_cannot_list_users
    refute UserPolicy.new(nil, User).index?
  end

  def test_admins_see_every_user
    assert_equal User.count, UserPolicy::Scope.new(users(:raul), User).resolve.count
  end

  def test_other_users_see_nobody
    assert_empty UserPolicy::Scope.new(users(:brenda), User).resolve
  end
end
