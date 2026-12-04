# Turns a guided-session script into timed lines for the player.
# Times are estimated from the script itself (words at a calm speaking pace plus
# each [pausa N s]); the player scales them to the recording's real length.
class ScriptCues
  WORDS_PER_MINUTE = 110
  PAUSE = /\[pausa (\d+) s\]/

  Cue = Data.define(:text, :at)
  Result = Data.define(:cues, :total)

  def self.call(script) = new(script).call

  def initialize(script)
    @script = script.to_s
  end

  def call
    cues = []
    clock = 0.0

    @script.split(PAUSE).each_with_index do |part, index|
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

  private
    def sentences(part)
      part.squish.split(/(?<=[.!?…])\s+/).reject(&:blank?)
    end

    def seconds_to_say(sentence)
      sentence.split.size * 60.0 / WORDS_PER_MINUTE
    end
end
