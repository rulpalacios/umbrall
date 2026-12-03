#!/usr/bin/env ruby
# Stop hook: before Claude finishes a turn, run the tests related to changed files.
# - Failing tests block the stop (exit 2) so Claude fixes them.
# - App code changed with no test changed gets one reminder (TDD).
# Only blocks once per turn (stop_hook_active) to avoid loops.
require "json"
require "open3"

input = JSON.parse($stdin.read) rescue {}
exit 0 if input["stop_hook_active"]

Dir.chdir(ENV.fetch("CLAUDE_PROJECT_DIR", Dir.pwd))

changed = `git status --porcelain --untracked-files=all`.lines
  .map { |l| l[3..].strip.split(" -> ").last }
  .select { |f| File.file?(f) }

app_files  = changed.grep(%r{\Aapp/.*\.(rb|erb)\z})
test_files = changed.grep(%r{\Atest/.*_test\.rb\z})
exit 0 if app_files.empty? && test_files.empty?

def test_for(path)
  case path
  when %r{\Aapp/views/components/_(\w+)\.html\.erb\z} then "test/views/components/#{$1}_test.rb"
  when %r{\Aapp/(\w+)/(.+)\.rb\z}                    then "test/#{$1}/#{$2}_test.rb"
  end
end

related = (test_files + app_files.filter_map { |f| test_for(f) }).uniq.select { |f| File.file?(f) }

unless related.empty?
  out, status = Open3.capture2e("bin/rails", "test", *related)
  unless status.success?
    warn "Tests are failing. Fix them before finishing (tdd skill):\n#{out.lines.last(40).join}"
    exit 2
  end
end

untested = app_files.select { |f| (t = test_for(f)) && !test_files.include?(t) }
unless untested.empty?
  warn "App code changed without a matching test change (tdd skill):\n" +
       untested.map { |f| "  #{f} → #{test_for(f)}" }.join("\n") +
       "\nWrite the missing test first, or say briefly why none is needed."
  exit 2
end
