require "test_helper"

class AudioTimingsTest < ActiveSupport::TestCase
  LOG = <<~LOG
    Input #0, mp3, from 'Cansado - 3.mp3':
      Duration: 00:01:33.96, start: 0.025057, bitrate: 129 kb/s
    [silencedetect @ 0x1] silence_start: 7.20231
    [silencedetect @ 0x1] silence_end: 9.07243 | silence_duration: 1.87011
    [silencedetect @ 0x1] silence_start: 17.9413
    [silencedetect @ 0x1] silence_end: 19.7062 | silence_duration: 1.76488
  LOG

  def test_reads_the_duration
    assert_in_delta 93.96, AudioTimings.parse(LOG).duration, 0.001
  end

  def test_speech_runs_between_silences
    timings = AudioTimings.parse(LOG)

    assert_equal [ [ 0.0, 7.2 ], [ 9.07, 17.94 ], [ 19.71, 93.96 ] ], timings.segments
  end

  def test_a_recording_without_silences_is_one_segment
    timings = AudioTimings.parse("  Duration: 00:00:12.50, start: 0.0")

    assert_equal [ [ 0.0, 12.5 ] ], timings.segments
  end

  def test_durations_over_a_minute_and_an_hour
    assert_in_delta 3723.5, AudioTimings.parse("  Duration: 01:02:03.50,").duration, 0.001
  end

  def test_requires_the_duration
    assert_raises(ArgumentError) { AudioTimings.parse("[silencedetect] silence_start: 1.0") }
  end

  def test_parses_a_real_ffmpeg_log
    timings = AudioTimings.parse(file_fixture("silences.log").read)

    assert_equal 17, timings.segments.size
  end

  def test_round_trips_through_json
    timings = AudioTimings.parse(LOG)

    assert_equal timings, AudioTimings.from_json(timings.to_json)
  end
end
