require "test_helper"

class ScriptCuesTest < ActiveSupport::TestCase
  def test_each_sentence_is_a_cue_timed_by_its_words
    result = ScriptCues.call("Hola. Respira despacio.")

    assert_equal [ "Hola.", "Respira despacio." ], result.cues.map(&:text)
    assert_equal 0, result.cues.first.at
    assert_in_delta 60.0 / 110, result.cues.second.at, 0.01
    assert_in_delta 3 * 60.0 / 110, result.total, 0.01
  end

  def test_pauses_add_silence_between_cues
    result = ScriptCues.call("Inhala. [pausa 4 s] Exhala.")

    assert_in_delta 60.0 / 110 + 4, result.cues.second.at, 0.01
  end

  def test_a_trailing_pause_counts_toward_the_total
    result = ScriptCues.call("Listo. [pausa 3 s]")

    assert_in_delta 60.0 / 110 + 3, result.total, 0.01
  end

  def test_pause_markers_are_never_shown
    result = ScriptCues.call("Uno. [pausa 2 s] [pausa 3 s] Dos.")

    assert_equal [ "Uno.", "Dos." ], result.cues.map(&:text)
    assert_in_delta 60.0 / 110 + 5, result.cues.second.at, 0.01
  end

  def test_keeps_question_marks_and_line_breaks_inside_a_sentence
    result = ScriptCues.call("¿Cómo estás?\n\nBien, gracias.")

    assert_equal [ "¿Cómo estás?", "Bien, gracias." ], result.cues.map(&:text)
  end

  def test_an_empty_script_has_no_cues
    result = ScriptCues.call("")

    assert_empty result.cues
    assert_equal 0, result.total
  end
end
