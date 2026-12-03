require "test_helper"

class SessionTest < ActiveSupport::TestCase
  def test_belongs_to_a_user
    session = Session.new(user: nil)

    refute session.valid?
  end
end
