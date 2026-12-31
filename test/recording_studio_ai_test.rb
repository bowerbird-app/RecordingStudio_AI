# frozen_string_literal: true

require "test_helper"

class RecordingStudioAITest < Minitest::Test
  def test_version_matches_initial_addon_release
    assert_equal "0.28.0", RecordingStudioAI::VERSION
  end

  def test_admin_catalog_uses_public_rsa_registration
    admin_root = File.expand_path("../lib/recording_studio_ai/admin", __dir__)
    entry = File.read(File.expand_path("../lib/recording_studio_ai/admin_screens.rb", __dir__))
    manifest = File.read(File.join(admin_root, "manifest.rb"))

    assert_includes entry, 'require_relative "admin/manifest"'
    assert_includes manifest, "def self.register!"
    assert_includes manifest, "def self.load!"
    assert_includes manifest, "RecordingStudioAdmin.register_widget"
    assert_includes manifest, "RecordingStudioAdmin.register_screen"
    assert_includes manifest, "RecordingStudioAdmin.register_resource"
    assert_includes manifest, "RecordingStudioAdmin.register_section"
    assert File.exist?(File.join(admin_root, "provider_batches/screen.rb"))
    assert File.exist?(File.join(admin_root, "ai_runs_health/screen.rb"))
    assert File.exist?(File.join(admin_root, "metric_read.rb"))
    assert File.exist?(File.join(admin_root, "metric_widgets.rb"))
    assert_includes manifest, "RecordingStudioAIRunsHealthScreen"
    assert_includes manifest, "RecordingStudioAIFailedOverTimeWidget"
    resource = File.read(File.join(admin_root, "recording_studio_ai_retained_responses/resource.rb"))
    assert_includes resource, "Engine.routes.url_helpers.retained_response_path"
    refute_includes resource, "main_app.recording_studio_ai"
    refute_includes resource, "required_role: :admin"
    refute File.exist?(File.join(admin_root, "recording_studio_ai_overview/screen.rb"))
    refute_includes File.read(File.join(admin_root, "section.rb")), "class_eval"
    refute_includes manifest, "prepend"
  end

  def test_orchestrator_extracts_named_collaborators
    root = File.expand_path("../lib/recording_studio_ai/orchestration", __dir__)

    %w[
      planner.rb persistence.rb attempt_runner.rb plan_executor.rb
      stream_session.rb custom_tools.rb response_builder.rb
    ].each do |file|
      assert File.exist?(File.join(root, file)), "missing orchestration/#{file}"
    end
    assert_equal RecordingStudioAI::Orchestration::CancellationState,
                 RecordingStudioAI::Orchestrator::CancellationState
    assert_operator File.foreach(File.expand_path("../lib/recording_studio_ai/orchestrator.rb", __dir__)).count, :<, 120
  end

  def test_runtime_dependencies_are_declared
    specification = Gem::Specification.load(File.expand_path("../recording_studio_ai.gemspec", __dir__))
    dependencies = specification.runtime_dependencies.to_h { |dependency| [dependency.name, dependency.requirement] }

    expected = %w[
      csv flat_pack json_schemer openai rails
      recording_studio recording_studio_logs recording_studio_metrics
    ]
    assert_equal expected, dependencies.keys.sort
    assert_equal ">= 0.9.0, < 1.0", dependencies.fetch("recording_studio_metrics").to_s
    assert_equal ">= 0.8.0, < 1.0", dependencies.fetch("recording_studio_logs").to_s
    assert_equal ">= 7.0, < 8.0", dependencies.fetch("recording_studio").to_s
    assert_equal ">= 0.1.315", dependencies.fetch("flat_pack").to_s
    assert_equal "~> 0.103", dependencies.fetch("openai").to_s
    refute_includes dependencies.keys, "recording_studio_accessible"
    refute_includes dependencies.keys, "recording_studio_admin"

    shared_pins = [
      'gem "recording_studio", "~> 7.17", github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"',
      'gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"',
      'gem "recording_studio_logs", "~> 0.10", github: "bowerbird-app/RecordingStudio_logs", tag: "v0.10.0"',
      'gem "recording_studio_metrics", "~> 0.12", github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0"',
      'gem "view_component", "4.19.0"'
    ]
    %w[Gemfile test/dummy/Gemfile].each do |path|
      contents = File.read(File.expand_path("../#{path}", __dir__))
      assert_includes contents, "RecordingStudio_logs", path
      shared_pins.each do |line|
        assert_includes contents, line, path
      end
    end

    importmap = File.read(File.expand_path("../test/dummy/config/importmap.rb", __dir__))
    refute_includes importmap, "flat_pack/heroicons"
    refute_includes importmap, "flat-pack--icon"

    dummy_gemfile = File.read(File.expand_path("../test/dummy/Gemfile", __dir__))
    dummy_pins = [
      'gem "recording_studio_accessible", "~> 0.71", ' \
      'github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"',
      'gem "recording_studio_admin", "~> 2.34", ' \
      'github: "bowerbird-app/RecordingStudio_admin", tag: "v2.34.1"',
      'gem "recording_studio_orderable", "~> 0.13", ' \
      'github: "bowerbird-app/RecordingStudio_orderable", tag: "v0.13.0"',
      'gem "recording_studio_trashable", "~> 1.4", ' \
      'github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.4.0", require: false',
      'gem "recording_studio_root_switchable", "~> 0.23", ' \
      'github: "bowerbird-app/RecordingStudio_root_switchable", tag: "v0.23.0"',
      'gem "recording_studio_cache", "~> 0.11", ' \
      'github: "bowerbird-app/RecordingStudio_cache", tag: "v0.11.0"'
    ]
    dummy_pins.each do |line|
      assert_includes dummy_gemfile, line
    end
  end

  def test_phase_six_ships_concrete_providers_without_example_surfaces
    root = File.expand_path("..", __dir__)
    migration_files = Dir[File.join(root, "db/migrate/*.rb")]

    assert_equal 14, migration_files.size
    migrate_paths = RecordingStudioAI::Engine.paths["db/migrate"].existent
    guard = migrate_paths.any? do |dir|
      Dir.children(dir).any? { |name| name.end_with?("refresh_recording_studio_ai_terminal_guards.rb") }
    end
    assert guard, "install:migrations reads Engine db/migrate"
    expected_migration_fragments.each do |fragment|
      assert migration_files.any? { |file| file.include?(fragment) }, fragment
    end
    assert File.exist?(File.join(root, "lib/recording_studio_ai/providers/base.rb"))
    assert File.exist?(File.join(root, "lib/recording_studio_ai/providers/openai.rb"))
    assert File.exist?(File.join(root, "lib/recording_studio_ai/providers/gemini.rb"))
    refute File.exist?(File.join(root, "lib/recording_studio_ai/services/example_service.rb"))
    refute File.exist?(File.join(root, "app/controllers/recording_studio_ai/home_controller.rb"))
  end

  def expected_migration_fragments
    %w[
      create_recording_studio_ai_persistence_tables
      harden_recording_studio_ai_persistence
      enforce_recording_studio_ai_history_integrity
      allow_recording_studio_ai_decision_executions
      allow_recording_studio_ai_tool_executions
      allow_recording_studio_ai_hosted_agent_runs
      add_root_recording_id_to_recording_studio_ai_call_logs
      add_prompt_attribution_to_recording_studio_ai_runs
      remove_prompt_namespace_and_short_name_from_recording_studio_ai_runs
      refresh_recording_studio_ai_terminal_guards
      allow_late_hosted_turn_usage_on_recording_studio_ai_runs
    ]
  end

  def test_dummy_host_mounts_addon_and_preserves_recording_studio
    routes = File.read(File.expand_path("dummy/config/routes.rb", __dir__))
    recording_studio_initializer =
      File.read(File.expand_path("dummy/config/initializers/recording_studio.rb", __dir__))

    assert_includes routes, 'mount RecordingStudioAI::Engine, at: "/recording_studio_ai"'
    assert_includes routes, 'mount RecordingStudioAccessible::Engine, at: "/recording_studio_accessible"'
    assert_includes recording_studio_initializer, "config.require_recordable_declarations = true"
  end

  def test_dummy_home_links_to_addon_screens
    home = File.read(File.expand_path("dummy/app/views/home/index.html.erb", __dir__))

    assert_includes home, 'title: "Recording Studio AI"'
    assert_includes home, "Playground"
    assert_includes home, "Config"
    assert_includes home, "Methods"
    assert_includes home, 'href: "/admin"'
    refute_includes home, "/recording_studio_ai/admin"
    assert_includes home, "/admin/screens/ai_calls"
    refute_includes home, "Foundation ready"
  end

  def test_persistence_models_are_non_recordable_infrastructure
    refute File.exist?(File.expand_path("../app/models/recording_studio_ai/home.rb", __dir__))
    assert File.exist?(File.expand_path("../app/models/recording_studio_ai/run.rb", __dir__))
    assert File.exist?(File.expand_path("../app/models/recording_studio_ai/attempt.rb", __dir__))
    assert File.exist?(File.expand_path("../app/models/recording_studio_ai/custom_tool_invocation.rb", __dir__))
    assert File.exist?(File.expand_path("../app/models/recording_studio_ai/batch.rb", __dir__))
    assert File.exist?(File.expand_path("../app/models/recording_studio_ai/batch_item.rb", __dir__))
    assert File.exist?(File.expand_path("../app/models/recording_studio_ai/response.rb", __dir__))
  end

  def test_saved_reply_and_admin_widgets_use_flatpack_tables_modals_and_charts
    path = File.expand_path("../app/views/recording_studio_ai/retained_responses/show.html.erb", __dir__)
    contents = File.read(path)
    refute_match(/<table[\s>]/, contents, "#{path} still has a raw table")
    refute_match(/<pre[\s>]/, contents, "#{path} still has a raw pre")
    refute_includes contents, "FlatPack::Table::Component"
    assert_includes contents, "FlatPack::Grid::Component"
    assert_includes contents, "FlatPack::Card::Component"
    assert_includes contents, "FlatPack::List::Component"
    assert_includes contents, "FlatPack::Link::Component"
    assert_includes contents, "simple_format"
    assert_includes contents, "FlatPack::Collapse::Component"
    assert_includes contents, "FlatPack::CodeBlock::Component"
    refute_includes contents, "Not kept."
    assert_includes contents, 'RecordingStudio.t("recording_studio.ai.retained_responses.page_title")'
    assert_includes contents, "content_for :title"
    assert_includes contents, "flat_pack_page_nav"
    assert_includes contents, "anchor_href:"
    assert_includes contents, "recording_studio_page_nav_right"
    refute_includes contents, "recording_studio_page_nav("
    refute_includes contents, "style: :elevated"

    widgets = File.read(File.expand_path("../lib/recording_studio_ai/admin/recording_studio_ai_widgets.rb", __dir__))
    assert_includes widgets, "FlatPack::Modal::Component"
    assert_includes widgets, "FlatPack::Chart::Component"
    assert_includes widgets, "FlatPack::Link::Component"
    assert_includes widgets, "FlatPack::Card::Component"
    assert_includes widgets, "background: :default"
    assert_includes widgets, "border: :none"
    assert_includes widgets, "shadow: :none"
    assert_includes widgets, "hover: :none"
    assert_includes widgets, "padding: :md"
    refute_includes widgets, "style: :"
    refute_includes widgets, 'class: "grid gap-4 text-sm"'
    refute_includes widgets, "prompt_namespace"
    refute_includes widgets, "click->flat-pack--modal#clickBackdrop"
  end
end
