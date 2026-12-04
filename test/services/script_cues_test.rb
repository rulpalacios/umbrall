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

  def test_with_real_timings_each_fragment_starts_where_the_recording_says
    timings = AudioTimings.new(duration: 20.0, segments: [ [ 0.0, 4.0 ], [ 6.0, 18.0 ] ])

    result = ScriptCues.call("Hola. [pausa 9 s] Respira despacio. Suelta el aire.", timings:)

    assert_equal [ 0.0, 6.0 ], [ result.cues[0].at, result.cues[1].at ]
    assert_equal 20.0, result.total
  end

  def test_with_real_timings_sentences_share_their_fragment_by_words
    timings = AudioTimings.new(duration: 20.0, segments: [ [ 0.0, 4.0 ], [ 6.0, 18.0 ] ])

    result = ScriptCues.call("Hola. [pausa 9 s] Respira despacio. Suelta el aire.", timings:)

    assert_in_delta 6.0 + 12.0 * 2 / 5, result.cues[2].at, 0.01
  end

  def test_timings_that_do_not_match_the_script_are_ignored
    timings = AudioTimings.new(duration: 20.0, segments: [ [ 0.0, 20.0 ] ])

    result = ScriptCues.call("Inhala. [pausa 4 s] Exhala.", timings:)

    assert_in_delta 60.0 / 110 + 4, result.cues.second.at, 0.01
  end
end
