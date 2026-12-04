# Picks what could help someone right now, given how they arrive.
class Recommend
  Practice = Data.define(:title, :description, :audio, :script_file) do
    def initialize(title:, description:, audio: nil, script_file: nil) = super

    def playable? = audio.present?

    # Where the recording for this length lives in the bucket, e.g. "Tired/5min/Cansado - 5.mp3".
    def audio_path(duration) = (format(audio, minutes: duration.minutes) if playable?)

    # The text the recording reads, from app/content/scripts.
    def script(duration)
      Rails.root.join("app/content/scripts", format(script_file, minutes: duration.minutes)).read if script_file
    end

    # Where the voice really speaks in the recording, saved next to the script.
    def timings(duration)
      return unless script_file

      path = Rails.root.join("app/content/scripts", format(script_file, minutes: duration.minutes).sub(/\.txt\z/, ".timings.json"))
      AudioTimings.from_json(path.read) if path.exist?
    end

    def audio_url(duration)
      return unless playable?

      path = audio_path(duration).split("/").map { |part| ERB::Util.url_encode(part) }.join("/")
      "#{Rails.configuration.x.audio_base_url.to_s.chomp("/")}/#{path}"
    end
  end
  Result = Data.define(:main, :alternatives)

  PRACTICES = {
    "inquieto" => [
      [ "Soltar la tensión", "Respiración lenta, una voz que acompaña" ],
      [ "Ancla en el cuerpo", "Sentir los pies, el peso, el aire" ],
      [ "Respiración cuadrada", "Solo respirar, sin voz" ]
    ],
    "mente-llena" => [
      [ "Volver al presente", "Una cosa a la vez" ],
      [ "Contar respiraciones", "Del uno al diez, y de nuevo" ],
      [ "Sonidos alrededor", "Escuchar sin juzgar" ]
    ],
    "cansado" => [
      [ "Descanso consciente", "Cerrar los ojos y soltar", "Tired/%{minutes}min/Cansado - %{minutes}.mp3", "cansado/descanso-consciente-%{minutes}.txt" ],
      [ "Despertar suave", "Respiración que da energía" ],
      [ "Estirar y respirar", "Un poco de movimiento" ]
    ],
    "triste" => [
      [ "Un lugar suave", "Amabilidad contigo" ],
      [ "Lo que sí está bien", "Notar lo pequeño" ],
      [ "Solo respirar", "Sin metas, sin esfuerzo" ]
    ],
    "en-calma" => [
      [ "Gratitud breve", "Guardar este momento" ],
      [ "Atención abierta", "Estar, sin hacer" ],
      [ "Intención del día", "Una palabra para hoy" ]
    ],
    "no-se" => [
      [ "¿Cómo estás, de verdad?", "Una pausa para escucharte" ],
      [ "Solo respirar", "Sin metas, sin esfuerzo" ],
      [ "Escaneo suave", "Del cuerpo hacia adentro" ]
    ]
  }.freeze

  def self.call(mood:) = new(mood:).call

  def initialize(mood:)
    raise ArgumentError, "mood is required" unless mood

    @mood = mood
  end

  def call
    main, *alternatives = PRACTICES.fetch(@mood.key).map { |title, description, audio, script_file| Practice.new(title:, description:, audio:, script_file:) }
    Result.new(main:, alternatives:)
  end
end
