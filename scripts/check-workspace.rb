#!/usr/bin/env ruby
# frozen_string_literal: true

require "open3"
require "pathname"
require "yaml"

control_plane = ARGV[0] ? File.expand_path(ARGV[0]) : File.expand_path("..", __dir__)
registry_path = File.expand_path(ARGV[1] || "registry/repos.yaml", control_plane)

TOP_LEVEL_KEYS = %w[version repositories].freeze
REPOSITORY_KEYS = %w[name github path kind responsibility authoritative_files].freeze

def fail_with(message)
  warn message
  exit 1
end

def github_slug(remote)
  match = remote.strip.match(
    %r{\A(?:git@github\.com:|https://github\.com/|ssh://(?:git@)?github\.com/|git://github\.com/)([A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+?)(?:\.git)?/?\z}
  )
  match && match[1]
end

def non_empty_string?(value)
  value.is_a?(String) && !value.strip.empty?
end

def git_output(path, *arguments)
  stdout, stderr, status = Open3.capture3("git", "-C", path, *arguments)
  [stdout.strip, stderr.strip, status.success?]
end

fail_with("Registry not found: #{registry_path}") unless File.file?(registry_path)

begin
  registry = YAML.safe_load(File.read(registry_path), permitted_classes: [], aliases: false)
rescue Psych::Exception => error
  fail_with("Invalid registry YAML: #{error.message}")
end

fail_with("Invalid registry: expected a mapping") unless registry.is_a?(Hash)

schema_errors = []
(registry.keys - TOP_LEVEL_KEYS).each do |key|
  schema_errors << "SCHEMA unexpected top-level key: #{key}"
end
schema_errors << "SCHEMA version must equal 1" unless registry["version"] == 1

repositories = registry["repositories"]
unless repositories.is_a?(Array)
  schema_errors << "SCHEMA repositories must be a list"
  repositories = []
end

seen_names = {}
seen_slugs = {}
seen_paths = {}

repositories.each_with_index do |repository, index|
  unless repository.is_a?(Hash)
    schema_errors << "SCHEMA repositories[#{index}] must be a mapping"
    next
  end

  label = non_empty_string?(repository["name"]) ? repository["name"] : "repositories[#{index}]"

  (REPOSITORY_KEYS - repository.keys).each do |key|
    schema_errors << "SCHEMA #{label} is missing key: #{key}"
  end
  (repository.keys - REPOSITORY_KEYS).each do |key|
    schema_errors << "SCHEMA #{label} has unexpected key: #{key}"
  end

  name = repository["name"]
  github = repository["github"]
  path = repository["path"]
  kind = repository["kind"]
  responsibility = repository["responsibility"]
  authoritative_files = repository["authoritative_files"]

  unless non_empty_string?(name) && name.match?(/\A[a-z0-9][a-z0-9-]*\z/)
    schema_errors << "SCHEMA #{label}.name must use lowercase letters, digits, and hyphens"
  end
  unless non_empty_string?(github) && github.match?(%r{\A[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+\z})
    schema_errors << "SCHEMA #{label}.github must use owner/repository form"
  end
  unless non_empty_string?(path) && !Pathname.new(path).absolute?
    schema_errors << "SCHEMA #{label}.path must be a non-empty relative string"
  end
  schema_errors << "SCHEMA #{label}.kind must be a non-empty string" unless non_empty_string?(kind)
  unless non_empty_string?(responsibility)
    schema_errors << "SCHEMA #{label}.responsibility must be a non-empty string"
  end
  unless authoritative_files.is_a?(Array) && authoritative_files.all? { |file| non_empty_string?(file) }
    schema_errors << "SCHEMA #{label}.authoritative_files must be a list of non-empty strings"
  end

  if non_empty_string?(name)
    schema_errors << "SCHEMA duplicate repository name: #{name}" if seen_names.key?(name)
    seen_names[name] = true
  end
  if non_empty_string?(github)
    schema_errors << "SCHEMA duplicate GitHub slug: #{github}" if seen_slugs.key?(github)
    seen_slugs[github] = true
  end
  if non_empty_string?(path)
    expanded_path = File.expand_path(path, control_plane)
    schema_errors << "SCHEMA duplicate checkout path: #{path}" if seen_paths.key?(expanded_path)
    seen_paths[expanded_path] = true
  end
end

unless schema_errors.empty?
  schema_errors.each { |error| warn error }
  fail_with("Registry validation failed: #{schema_errors.length} error#{schema_errors.length == 1 ? "" : "s"}")
end

errors = []

repositories.each do |repository|
  name = repository["name"]
  expected_slug = repository["github"]
  path = File.expand_path(repository["path"], control_plane)

  unless File.directory?(path)
    errors << "MISSING #{name}: expected #{path}; clone git@github.com:#{expected_slug}.git"
    next
  end

  inside_worktree, git_error, git_ok = git_output(path, "rev-parse", "--is-inside-work-tree")
  unless git_ok && inside_worktree == "true"
    detail = git_error.empty? ? "not a Git worktree" : git_error
    errors << "GIT #{name}: #{path} is invalid (#{detail})"
    next
  end

  origin, origin_error, origin_ok = git_output(path, "remote", "get-url", "origin")
  unless origin_ok
    errors << "REMOTE #{name}: cannot read origin (#{origin_error})"
    next
  end

  actual_slug = github_slug(origin)
  unless actual_slug == expected_slug
    errors << "REMOTE #{name}: expected #{expected_slug}, got #{actual_slug || origin}"
    next
  end

  puts "OK #{name}: #{path}"
end

unless errors.empty?
  errors.each { |error| warn error }
  warn "Workspace check failed: #{errors.length} error#{errors.length == 1 ? "" : "s"}"
  exit 1
end

count = repositories.length
puts "Workspace check passed: #{count} #{count == 1 ? "repository" : "repositories"}"
