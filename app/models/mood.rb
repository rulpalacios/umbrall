class Mood < Data.define(:key, :label, :acknowledgement)
  ALL = [
    new(key: "inquieto", label: "Inquieto, con algo de ansiedad", acknowledgement: "Gracias por notarlo. Vamos despacio."),
    new(key: "mente-llena", label: "Con la mente muy llena", acknowledgement: "Está bien. Hagamos un poco de espacio."),
    new(key: "cansado", label: "Cansado", acknowledgement: "Tu cuerpo te está hablando. Escuchémoslo."),
    new(key: "triste", label: "Un poco triste", acknowledgement: "No tienes que cambiarlo. Solo acompañarlo."),
    new(key: "en-calma", label: "En calma", acknowledgement: "Qué bueno. Quedémonos un rato aquí."),
    new(key: "no-se", label: "No sé muy bien", acknowledgement: "Está bien no saberlo. Empecemos por respirar.")
  ].freeze

  def self.all = ALL

  def self.find(key) = ALL.find { |mood| mood.key == key.to_s }

  def uncertain? = key == "no-se"
end
