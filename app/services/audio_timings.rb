# Where the voice speaks in a recording, read from ffmpeg's silencedetect output:
#
#   ffmpeg -i session.mp3 -af silencedetect=noise=-40dB:d=0.8 -f null - 2>&1
#
# Each speech segment is the text between two [pausa N s] marks of its script.
class AudioTimings < Data.define(:duration, :segments)
  DURATION = /Duration: (\d+):(\d+):(\d+(?:\.\d+)?)/
  SILENCE_START = /silence_start: (\d+(?:\.\d+)?)/
  SILENCE_END = /silence_end: (\d+(?:\.\d+)?)/

  def self.parse(log)
    match = log.match(DURATION) or raise ArgumentError, "no Duration in the ffmpeg log"
    hours, minutes, seconds = match.captures
    duration = (hours.to_i * 3600 + minutes.to_i * 60 + seconds.to_f).round(2)

    starts = log.scan(SILENCE_START).flatten.map { |time| time.to_f.round(2) }
    ends = log.scan(SILENCE_END).flatten.map { |time| time.to_f.round(2) }

    new(duration:, segments: [ 0.0, *ends ].zip([ *starts, duration ]))
  end

  def self.from_json(json)
    data = JSON.parse(json)
    new(duration: data.fetch("duration"), segments: data.fetch("segments"))
  end

  def to_json(*) = to_h.to_json
end
