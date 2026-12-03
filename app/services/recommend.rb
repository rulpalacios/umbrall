# Picks what could help someone right now, given how they arrive.
class Recommend
  Practice = Data.define(:title, :description)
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
      [ "Descanso consciente", "Cerrar los ojos y soltar" ],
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
    main, *alternatives = PRACTICES.fetch(@mood.key).map { |title, description| Practice.new(title:, description:) }
    Result.new(main:, alternatives:)
  end
end
