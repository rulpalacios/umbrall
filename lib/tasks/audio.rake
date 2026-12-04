require "shellwords"

namespace :audio do
  desc "Save where the voice speaks in a recording, next to its script. " \
       "Usage: bin/rails audio:timings FILE='tmp/audio/Cansado - 3.mp3' SCRIPT=cansado/descanso-consciente-3"
  task timings: :environment do
    file = ENV.fetch("FILE")
    script = Rails.root.join("app/content/scripts", "#{ENV.fetch("SCRIPT")}.txt")
    log = `ffmpeg -hide_banner -nostats -i #{Shellwords.escape(file)} -af silencedetect=noise=-40dB:d=0.8 -f null - 2>&1`

    timings = AudioTimings.parse(log)
    pauses = script.read.scan(ScriptCues::PAUSE).size

    if timings.segments.size != pauses + 1
      abort "Found #{timings.segments.size - 1} silences but the script has #{pauses} pauses. " \
            "Listen for a missing or extra pause, or adjust silencedetect's d= in this task."
    end

    output = script.sub_ext(".timings.json")
    output.write(JSON.pretty_generate(timings.to_h) + "\n")
    puts "Wrote #{output.relative_path_from(Rails.root)} (#{timings.duration}s, #{pauses} pauses)"
  end
end
