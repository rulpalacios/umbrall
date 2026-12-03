require "test_helper"

class DurationTest < ActiveSupport::TestCase
  def test_offers_three_lengths
    assert_equal [ 3, 5, 10 ], Duration.all.map(&:minutes)
  end

  def test_finds_a_duration_by_minutes_given_as_text
    duration = Duration.find("5")

    assert_equal 5, duration.minutes
    assert_equal "lo justo", duration.label
  end

  def test_returns_nil_for_a_length_that_is_not_offered
    assert_nil Duration.find("7")
  end

  def test_returns_nil_for_zero_negative_or_garbage
    assert_nil Duration.find("0")
    assert_nil Duration.find("-5")
    assert_nil Duration.find("cinco")
    assert_nil Duration.find(nil)
  end
end
