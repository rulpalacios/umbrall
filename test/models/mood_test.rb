require "test_helper"

class MoodTest < ActiveSupport::TestCase
  def test_lists_the_six_moods_in_order
    assert_equal %w[inquieto mente-llena cansado triste en-calma no-se], Mood.all.map(&:key)
  end

  def test_finds_a_mood_by_key
    mood = Mood.find("cansado")

    assert_equal "Cansado", mood.label
    assert_equal "Tu cuerpo te está hablando. Escuchémoslo.", mood.acknowledgement
  end

  def test_returns_nil_for_an_unknown_key
    assert_nil Mood.find("feliz")
  end

  def test_returns_nil_for_a_blank_key
    assert_nil Mood.find(nil)
    assert_nil Mood.find("")
  end

  def test_only_not_sure_is_an_uncertain_answer
    assert_equal [ "no-se" ], Mood.all.select(&:uncertain?).map(&:key)
  end
end
