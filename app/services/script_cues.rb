# Turns a guided-session script into timed lines for the player.
# With the recording's AudioTimings, each fragment between [pausa N s] marks starts
# where the voice really starts it. Without them, times are estimated from the script
# (words at a calm speaking pace plus each pause).
class ScriptCues
  WORDS_PER_MINUTE = 110
  PAUSE = /\[pausa (\d+) s\]/

  Cue = Data.define(:text, :at)
  Result = Data.define(:cues, :total)

  def self.call(script, timings: nil) = new(script, timings:).call

  def initialize(script, timings: nil)
    @script = script.to_s
    @timings = timings
  end

  def call
    fragments = @script.split(PAUSE, -1).each_slice(2).map(&:first)
    return from_timings(fragments) if @timings && @timings.segments.size == fragments.size

    estimate
  end

  private
    def from_timings(fragments)
      cues = fragments.zip(@timings.segments).flat_map do |fragment, (start, finish)|
        sentences = sentences(fragment)
        words = sentences.sum { |sentence| sentence.split.size }.nonzero? || 1
        clock = start

        sentences.map do |sentence|
          Cue.new(text: sentence, at: clock.round(2)).tap do
            clock += (finish - start) * sentence.split.size / words
          end
        end
      end

      Result.new(cues:, total: @timings.duration)
    end

    def estimate
      cues = []
      clock = 0.0

      @script.split(PAUSE, -1).each_with_index do |part, index|
        if index.odd?
          clock += part.to_i
          next
        end

        sentences(part).each do |sentence|
          cues << Cue.new(text: sentence, at: clock.round(2))
          clock += seconds_to_say(sentence)
        end
      end

      Result.new(cues:, total: clock.round(2))
    end

    def sentences(part)
      part.squish.split(/(?<=[.!?…])\s+/).reject(&:blank?)
    end

    def seconds_to_say(sentence)
      sentence.split.size * 60.0 / WORDS_PER_MINUTE
    end
end
