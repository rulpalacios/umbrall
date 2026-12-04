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

  def test_resting_when_tired_has_a_recording_for_each_length
    practice = Recommend.call(mood: Mood.find("cansado")).main

    assert practice.playable?
    assert_equal "Tired/3min/Cansado - 3.mp3", practice.audio_path(Duration.find("3"))
    assert_equal "Tired/5min/Cansado - 5.mp3", practice.audio_path(Duration.find("5"))
    assert_equal "Tired/10min/Cansado - 10.mp3", practice.audio_path(Duration.find("10"))
  end

  def test_audio_url_escapes_spaces_in_the_file_name
    practice = Recommend.call(mood: Mood.find("cansado")).main

    assert_equal "https://audio.example.test/Tired/5min/Cansado%20-%205.mp3", practice.audio_url(Duration.find("5"))
  end

  def test_practices_without_a_recording_are_not_playable
    result = Recommend.call(mood: Mood.find("inquieto"))

    refute result.main.playable?
    assert_nil result.main.audio_url(Duration.find("5"))
  end

  def test_alternatives_have_no_recording_yet
    result = Recommend.call(mood: Mood.find("cansado"))

    refute result.alternatives.any?(&:playable?)
  end

  def test_resting_when_tired_has_a_script_for_each_length
    practice = Recommend.call(mood: Mood.find("cansado")).main

    assert_match(/\AHola\. Este es un momento para descansar/, practice.script(Duration.find("3")))
    assert_match(/\AHola\. Estás cansado, y está bien\./, practice.script(Duration.find("5")))
    assert_match(/\AHola\. Llegaste cansado/, practice.script(Duration.find("10")))
  end

  def test_practices_without_a_recording_have_no_script
    assert_nil Recommend.call(mood: Mood.find("inquieto")).main.script(Duration.find("5"))
  end

  def test_resting_when_tired_knows_the_real_timings_of_each_recording
    practice = Recommend.call(mood: Mood.find("cansado")).main

    assert_in_delta 93.96, practice.timings(Duration.find("3")).duration, 0.01
    assert_in_delta 140.28, practice.timings(Duration.find("5")).duration, 0.01
    assert_in_delta 249.73, practice.timings(Duration.find("10")).duration, 0.01
  end

  def test_practices_without_a_recording_have_no_timings
    assert_nil Recommend.call(mood: Mood.find("inquieto")).main.timings(Duration.find("5"))
  end
end
