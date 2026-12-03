require "test_helper"

class RecommendTest < ActiveSupport::TestCase
  def test_recommends_a_main_practice_and_two_alternatives
    result = Recommend.call(mood: Mood.find("cansado"))

    assert_equal "Descanso consciente", result.main.title
    assert_equal "Cerrar los ojos y soltar", result.main.description
    assert_equal [ "Despertar suave", "Estirar y respirar" ], result.alternatives.map(&:title)
  end

  def test_every_mood_has_recommendations
    Mood.all.each do |mood|
      result = Recommend.call(mood: mood)

      assert result.main, "no main practice for #{mood.key}"
      assert_equal 2, result.alternatives.size, "wrong alternatives for #{mood.key}"
    end
  end

  def test_requires_a_mood
    assert_raises(ArgumentError) { Recommend.call(mood: nil) }
  end
end
