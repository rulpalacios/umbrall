#!/usr/bin/env ruby
# PostToolUse: revisa vistas recién editadas contra el sistema visual de Umbrall.
# Sale con 2 para que Claude vea el problema y lo corrija.
require "json"

input = JSON.parse($stdin.read) rescue exit(0)
path = input.dig("tool_input", "file_path").to_s
exit 0 unless path.match?(%r{/app/(views|helpers|components)/.*\.(erb|rb|html)\z})
exit 0 unless File.file?(path)

CHECKS = {
  /\b(?:bg|text|border|fill|stroke|ring|outline|decoration|from|via|to|shadow)-\[#/ =>
    "color arbitrario: usa un token de color (bg-ground, text-ink-soft…) o agrégalo en @theme",
  /\b(?:text|leading|tracking|rounded)-\[/ =>
    "valor arbitrario de tipografía o radio: usa los tokens text-*, rounded-input, rounded-card",
  /style="[^"]*#\h{3,8}/ =>
    "color en estilo inline: usa clases con tokens",
  /\banimate-bounce\b/ =>
    "nada rebota: usa animate-breath o una transición de 200 ms",
  /@apply\b/ =>
    "@apply en una vista: crea un @utility en app/assets/tailwind/application.css o un partial",
  /\b(?:bg|text|border)-(?:white|black|gray|slate|zinc|neutral|stone|red|blue|green|indigo|violet|purple)-?\d*\b/ =>
    "color de la paleta de Tailwind (desactivada): usa ground, surface, line, ink, ink-soft, accent o mist"
}.freeze

problems = []
File.foreach(path).with_index(1) do |line, n|
  CHECKS.each { |re, msg| problems << "  línea #{n}: #{msg}" if line.match?(re) }
end
exit 0 if problems.empty?

warn "#{File.basename(path)} no sigue el sistema visual (.claude/rules/ui.md):\n#{problems.uniq.join("\n")}"
exit 2
