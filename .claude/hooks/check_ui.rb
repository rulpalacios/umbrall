#!/usr/bin/env ruby
# PostToolUse hook: checks freshly edited views against Umbrall's design system.
# Exits 2 so Claude sees the problems and fixes them.
require "json"

input = JSON.parse($stdin.read) rescue exit(0)
path = input.dig("tool_input", "file_path").to_s
exit 0 unless path.match?(%r{/app/(views|helpers)/})
exit 0 unless File.file?(path)

problems = []

if path.include?("/app/views/") && !path.end_with?(".erb")
  problems << "  views are always .erb (got #{File.extname(path)})"
end

CHECKS = {
  /\b(?:bg|text|border|fill|stroke|ring|outline|decoration|from|via|to|shadow)-\[#/ =>
    "arbitrary color: use a color token (bg-ground, text-ink-soft…) or add one to @theme",
  /\b(?:text|leading|tracking|rounded)-\[/ =>
    "arbitrary type or radius value: use the text-*, tracking-*, rounded-input/rounded-card tokens",
  /style="[^"]*#\h{3,8}/ =>
    "inline style color: use token classes",
  /\b(?:bg|text|border)-(?:white|black|gray|slate|zinc|neutral|stone|red|blue|green|indigo|violet|purple)(?:-\d+)?\b/ =>
    "Tailwind default palette is disabled: use ground, surface, line, ink, ink-soft, accent or mist",
  /\banimate-bounce\b/ =>
    "nothing bounces: use animate-breath or a 200 ms transition",
  /@apply\b/ =>
    "@apply in a view: use token classes, or a partial if this is the third copy",
  /<script(?![^>]*type="(?:application\/ld\+json|importmap)")/ =>
    "inline <script>: use a Stimulus controller"
}.freeze

File.foreach(path, encoding: "UTF-8").with_index(1) do |line, n|
  CHECKS.each { |re, msg| problems << "  line #{n}: #{msg}" if line.match?(re) }
end
exit 0 if problems.empty?

warn "#{File.basename(path)} breaks the design system (.claude/rules/ui.md):\n#{problems.uniq.join("\n")}"
exit 2
