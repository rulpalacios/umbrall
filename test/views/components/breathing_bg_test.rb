require "test_helper"

class BreathingBgComponentTest < ActionView::TestCase
  def test_is_hidden_from_screen_readers
    render "components/breathing_bg"

    assert_select "[aria-hidden=true]", minimum: 2
  end

  def test_stops_moving_with_reduced_motion
    render "components/breathing_bg"

    assert_select ".animate-breath.motion-reduce\\:animate-none"
  end

  def test_merges_extra_classes_on_the_breathing_layer
    render "components/breathing_bg", class: "animate-none"

    assert_select "div.animate-none[aria-hidden=true]"
  end
end
