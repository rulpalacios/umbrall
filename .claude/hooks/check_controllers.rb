#!/usr/bin/env ruby
# PostToolUse hook: keeps controllers and routes RESTful (.claude/rules/controllers.md).
# Exits 2 so Claude sees the problems and fixes them.
require "json"

input = JSON.parse($stdin.read) rescue exit(0)
path = input.dig("tool_input", "file_path").to_s
exit 0 unless File.file?(path)

REST_ACTIONS = %w[index show new create edit update destroy].freeze
problems = []

if path.match?(%r{/app/controllers/(?!concerns/).*_controller\.rb\z}) && !path.end_with?("/application_controller.rb")
  public_section = true
  File.foreach(path, encoding: "UTF-8").with_index(1) do |line, n|
    public_section = false if line.match?(/^\s*(private|protected)\s*$/)
    public_section = true  if line.match?(/^\s*public\s*$/)
    next unless public_section
    if (name = line[/^\s*def\s+(?!self\.)([a-z_][a-zA-Z0-9_?!]*)/, 1]) && !REST_ACTIONS.include?(name)
      problems << "  line #{n}: public action `#{name}` is not RESTful: make it a new resource with a standard action, or move it below `private`"
    end
  end
elsif path.end_with?("/config/routes.rb")
  File.foreach(path, encoding: "UTF-8").with_index(1) do |line, n|
    next unless line.match?(/^\s*(get|post|patch|put|delete|match)\s/)
    next if line.match?(%r{rails/health|rails/pwa|redirect\(|"auth/:provider/callback"})
    problems << "  line #{n}: ad-hoc route: use `resources`/`resource` with `only:`"
  end
else
  exit 0
end

exit 0 if problems.empty?

warn "#{File.basename(path)} breaks the REST rule (.claude/rules/controllers.md):\n#{problems.join("\n")}"
exit 2
