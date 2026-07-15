# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require "open3"
require "rbconfig"
require "tmpdir"

class CheckWorkspaceTest < Minitest::Test
  SCRIPT = File.expand_path("../scripts/check-workspace.rb", __dir__)

  def setup
    @tmpdir = Dir.mktmpdir("dondone-workspace-test")
    @control_plane = File.join(@tmpdir, "dondone-agents")
    FileUtils.mkdir_p(@control_plane)
    @registry = File.join(@control_plane, "repos.yaml")
  end

  def teardown
    FileUtils.remove_entry(@tmpdir)
  end

  def test_accepts_matching_checkout_and_origin
    create_repository("dondone-api", "git@github.com:dondone-dev/dondone-api.git")
    write_registry("dondone-api", "dondone-dev/dondone-api")

    stdout, stderr, status = run_validator

    assert status.success?, stderr
    assert_includes stdout, "OK dondone-api"
    assert_includes stdout, "Workspace check passed: 1 repository"
  end

  def test_resolves_explicit_control_plane_root_from_current_directory
    create_repository("dondone-api", "git@github.com:dondone-dev/dondone-api.git")
    write_registry("dondone-api", "dondone-dev/dondone-api")

    _stdout, stderr, status = Open3.capture3(
      RbConfig.ruby,
      SCRIPT,
      ".",
      @registry,
      chdir: @control_plane
    )

    assert status.success?, stderr
  end

  def test_rejects_missing_checkout
    write_registry("dondone-api", "dondone-dev/dondone-api")

    _stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stderr, "MISSING dondone-api"
    assert_includes stderr, File.join(@tmpdir, "dondone-api")
  end

  def test_rejects_mismatched_origin
    create_repository("dondone-api", "git@github.com:someone-else/dondone-api.git")
    write_registry("dondone-api", "dondone-dev/dondone-api")

    _stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stderr, "REMOTE dondone-api"
    assert_includes stderr, "expected dondone-dev/dondone-api"
    assert_includes stderr, "got someone-else/dondone-api"
  end

  def test_accepts_standard_ssh_url_origin
    create_repository("dondone-api", "ssh://git@github.com/dondone-dev/dondone-api.git")
    write_registry("dondone-api", "dondone-dev/dondone-api")

    _stdout, stderr, status = run_validator

    assert status.success?, stderr
  end

  def test_rejects_duplicate_repository_identity
    create_repository("dondone-api", "git@github.com:dondone-dev/dondone-api.git")
    write_registry("dondone-api", "dondone-dev/dondone-api", duplicate: true)

    _stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stderr, "SCHEMA duplicate repository name: dondone-api"
    assert_includes stderr, "SCHEMA duplicate GitHub slug: dondone-dev/dondone-api"
    assert_includes stderr, "SCHEMA duplicate checkout path: ../dondone-api"
  end

  def test_rejects_wrong_field_types_without_crashing
    File.write(
      @registry,
      <<~YAML
        version: 1
        repositories:
          - name: dondone-api
            github: dondone-dev/dondone-api
            path:
              - ../dondone-api
            kind: service
            responsibility: Test repository.
            authoritative_files: README.md
      YAML
    )

    _stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stderr, "SCHEMA dondone-api.path must be a non-empty relative string"
    assert_includes stderr, "SCHEMA dondone-api.authoritative_files must be a list of non-empty strings"
    refute_includes stderr, "TypeError"
  end

  def test_rejects_unknown_keys_and_malformed_github_slug
    File.write(
      @registry,
      <<~YAML
        version: 1
        generated_at: now
        repositories:
          - name: dondone-api
            github: https://github.com/dondone-dev/dondone-api
            path: ../dondone-api
            kind: service
            responsibility: Test repository.
            authoritative_files: []
            scripts: {}
      YAML
    )

    _stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stderr, "SCHEMA unexpected top-level key: generated_at"
    assert_includes stderr, "SCHEMA dondone-api has unexpected key: scripts"
    assert_includes stderr, "SCHEMA dondone-api.github must use owner/repository form"
  end

  private

  def create_repository(name, origin)
    path = File.join(@tmpdir, name)
    FileUtils.mkdir_p(path)
    system("git", "-C", path, "init", "--quiet", exception: true)
    system("git", "-C", path, "remote", "add", "origin", origin, exception: true)
  end

  def write_registry(name, github, duplicate: false)
    entries = [registry_entry(name, github)]
    entries << registry_entry(name, github) if duplicate
    File.write(
      @registry,
      "version: 1\nrepositories:\n#{entries.join}"
    )
  end

  def registry_entry(name, github)
    <<~YAML.gsub(/^/, "  ")
      - name: #{name}
        github: #{github}
        path: ../#{name}
        kind: service
        responsibility: Test repository.
        authoritative_files:
          - README.md
    YAML
  end

  def run_validator
    Open3.capture3(RbConfig.ruby, SCRIPT, @control_plane, @registry)
  end
end
