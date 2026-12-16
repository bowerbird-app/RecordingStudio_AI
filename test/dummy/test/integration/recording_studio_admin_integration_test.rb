# frozen_string_literal: true

require "test_helper"
require_relative "../../../support/i18n_backend_isolation"

class RecordingStudioAdminIntegrationTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  AI_SECTION_PATH = "/admin/sections/recording_studio_ai"

  setup do
    @user = User.create!(email: "admin-surface-#{SecureRandom.hex(4)}@example.com", password: "password123")
    workspace = Workspace.create!(name: "Admin surface workspace")
    @root_recording = ensure_root_recording!(workspace)
    @original_access_recording_resolver = RecordingStudioAdmin.configuration.access_recording_resolver
    @original_required_access_role = RecordingStudioAdmin.configuration.required_access_role
    @original_access_management_authorizer = RecordingStudioAccessible.configuration.access_management_authorizer
    RecordingStudioAdmin.configuration.access_recording_resolver = ->(_context) { @root_recording }
    RecordingStudioAdmin.configuration.required_access_role = :view
    RecordingStudioAccessible.configuration.access_management_authorizer = ->(**) { true }
  end

  teardown do
    RecordingStudioAdmin.configuration.access_recording_resolver = @original_access_recording_resolver
    RecordingStudioAdmin.configuration.required_access_role = @original_required_access_role
    RecordingStudioAccessible.configuration.access_management_authorizer = @original_access_management_authorizer
  end

  test "recording studio admin surface requires authentication" do
    get "/admin"

    assert_redirected_to new_user_session_path
  end

  test "recording studio admin surface includes recording studio ai section" do
    authenticate_for_admin!

    get AI_SECTION_PATH

    assert_response :success
    assert_includes response.body, "Recording Studio AI"
    refute_includes response.body, "href=\"/admin/screens/recording_studio_ai_overview\""
    refute_includes response.body, "href=\"/admin/screens/warnings\""
    refute_includes response.body, "/admin/screens/recording_studio_ai_overview?anchor_url="
    refute_includes response.body, "/admin/recording_studio_ai/admin"
    refute_includes response.body, "/recording_studio_ai/admin"
    assert_includes response.body, "Provider batches"
    assert_includes response.body, "Close"
    assert_includes response.body, "href=\"/admin\""
    refute_includes response.body, "Recording tree"
    refute_includes response.body, "AI Admin"
    assert_select "body[data-recording-studio-default-layout='true']", count: 1
    refute_includes response.body, "flat-pack--sidebar-layout"
    refute_includes response.body, "recording-studio-root-switchable--root-switch-dropdown"
  end

  test "methods guide documents the Recording Studio AI APIs" do
    authenticate_for_admin!

    get "/methods"

    assert_response :success
    assert_includes response.body, "Methods"
    assert_includes response.body, "RecordingStudioAI.generate"
    assert_includes response.body, "Inline prompt"
    assert_includes response.body, "Registered prompt"
    assert_includes response.body, "Registered custom tools"
    assert_includes response.body, "RecordingStudioAI.prompt(:customer_reply)"
    assert_includes response.body, "custom_tools:"
    assert_includes response.body, "lookup_project"
    assert_includes response.body, "merges with the prompt"
    assert_includes response.body, "RecordingStudioAI.refresh_batch_async"
    assert_includes response.body, "RecordingStudioAI.refresh_batch_from_webhook"
    assert_includes response.body, "RecordingStudioAI.models.fetch"
    refute_includes response.body, "RecordingStudioAI.models.register"
    refute_includes response.body, "RecordingStudioAI.tools.register"
    refute_includes response.body, "RecordingStudioAI.prompts.register"
    assert_includes response.body, "flat-pack--sidebar-layout"
    assert_select "body[data-recording-studio-default-layout='true']", count: 0
  end

  test "config guide documents providers models and profiles" do
    authenticate_for_admin!

    get "/config"

    assert_response :success
    assert_includes response.body, "Add a Provider"
    assert_includes response.body, "provider_key"
    assert_includes response.body, "config.&lt;provider_key&gt;_api_key"
    assert_includes response.body, "RecordingStudioAI.register_provider"
    assert_includes response.body, "class MyProvider"
    assert_includes response.body, "MY_PROVIDER_API_KEY"
    assert_includes response.body, "configuration_api_key"
    assert_includes response.body, "Add a Model"
    assert_includes response.body, "Create Profiles"
    assert_includes response.body, "Configuration parameters"
    assert_includes response.body, "RecordingStudioAI.models.register"
    assert_includes response.body, "RecordingStudioAI.generate"
    assert_includes response.body, "stream: true"
    assert_includes response.body, "lib/recording_studio_ai/models/"
    assert_includes response.body, "delivery"
    assert_includes response.body, "modalities"
    assert_includes response.body, ">Param<"
    assert_includes response.body, ">Required<"
    assert_includes response.body, ">Possible values<"
    assert_includes response.body, ">Default<"
    assert_includes response.body, ">Description<"

    parameters_table = Nokogiri::HTML(response.body).css("table").first
    rows = parameters_table.css("tbody tr")
    assert_equal ConfigController::CONFIG_OPTIONS.length, rows.length
    rows.each { |row| assert_equal 5, row.css("td").length, "expected five cells in #{row.text.squish}" }
    assert_includes parameters_table.text, "image/png"
    refute_includes response.body, "Implement the contract methods your models need"
    refute_includes response.body, "used by generate, stream, and batch"
    refute_includes response.body, "Configuration Reference"

    documented = ConfigController::CONFIG_OPTIONS.map { |option| option[:key] }
    assert_equal configuration_accessor_names.sort, documented.sort

    configuration_accessor_names.each do |name|
      assert_includes response.body, name, "expected /config to document #{name}"
      assert_includes response.body, "config.#{name}", "expected initializer example to set #{name}"
    end

    assert_includes response.body, "Override a Model"
    assert_includes response.body, "override: true"
    assert_includes response.body, "Create Custom Tools"
    assert_includes response.body, "Tool registration fields"
    assert_includes response.body, "Argument fields inside parameters"
    assert_includes response.body, "RecordingStudioAI.tools.register"
    assert_includes response.body, "Override a Tool"
    assert_includes response.body, "Register a Prompt"
    assert_includes response.body, "Prompt registration fields"
    assert_includes response.body, "RecordingStudioAI.prompts.register"
    assert_includes response.body, "Override a Prompt"
    assert_includes response.body, "overridable: true"
    refute_includes response.body, "Registry overrides"

    tables = Nokogiri::HTML(response.body).css("table")
    assert_operator tables.length, :>=, 4

    custom_tool_table = tables[1]
    custom_tool_rows = custom_tool_table.css("tbody tr")
    assert_equal ConfigController::CUSTOM_TOOL_OPTIONS.length, custom_tool_rows.length
    custom_tool_rows.each { |row| assert_equal 5, row.css("td").length, "expected five cells in #{row.text.squish}" }
    documented_tool_keys = ConfigController::CUSTOM_TOOL_OPTIONS.map { |option| option[:key] }
    assert_equal %w[
      key version override name description use_when do_not_use_when parameters returns cost latency
      read_only destructive requires_confirmation idempotent executor_label executor examples
    ], documented_tool_keys
    documented_tool_keys.each do |name|
      assert_includes custom_tool_table.text, name, "expected tool registration table to document #{name}"
    end

    parameter_table = tables[2]
    parameter_rows = parameter_table.css("tbody tr")
    assert_equal ConfigController::CUSTOM_TOOL_PARAMETER_OPTIONS.length, parameter_rows.length
    parameter_rows.each { |row| assert_equal 5, row.css("td").length, "expected five cells in #{row.text.squish}" }
    documented_parameter_keys = ConfigController::CUSTOM_TOOL_PARAMETER_OPTIONS.map { |option| option[:key] }
    assert_equal %w[name type required description allowed_values default], documented_parameter_keys
    documented_parameter_keys.each do |name|
      assert_includes parameter_table.text, name, "expected tool argument table to document #{name}"
    end

    prompt_table = tables[3]
    prompt_rows = prompt_table.css("tbody tr")
    assert_equal ConfigController::PROMPT_OPTIONS.length, prompt_rows.length
    prompt_rows.each { |row| assert_equal 5, row.css("td").length, "expected five cells in #{row.text.squish}" }
    documented_prompt_keys = ConfigController::PROMPT_OPTIONS.map { |option| option[:key] }
    assert_equal %w[
      owner key version name description inputs messages tools defaults overridable override
    ], documented_prompt_keys
    documented_prompt_keys.each do |name|
      assert_includes prompt_table.text, name, "expected prompt registration table to document #{name}"
    end
  end

  test "tables guide uses Flatpack tables" do
    authenticate_for_admin!

    get "/tables"

    assert_response :success
    assert_includes response.body, "recording_studio_ai_runs"
    assert_includes response.body, ">Column<"
    assert_includes response.body, "overflow-x-auto rounded-[var(--card-radius)] border border-[var(--table-border-color)]"
  end

  test "ai playground shows capability-driven generate form and batch section" do
    authenticate_for_admin!

    get "/ai_playground"

    assert_response :success
    assert_includes response.body, "Run generate"
    assert_includes response.body, "ai-playground-form"
    assert_includes response.body, "Auto (profile default)"
    assert_includes response.body, "name=\"ai_playground[model]\""
    assert_includes response.body, "name=\"ai_playground[prompt_key]\""
    assert_includes response.body, "Text Analysis"
    assert_includes response.body, "Osaka Weather"
    assert_includes response.body, "Text Summary"
    assert_includes response.body, "Use the available tools to inspect the supplied text"
    assert_includes response.body, "{{text}}"
    assert_includes response.body, "name=\"ai_playground[prompt_inputs][text]\""
    assert_includes response.body, "disabled=\"disabled\""
    assert_includes response.body, "Prompt text"
    assert_includes response.body, "Streaming"
    assert_includes response.body, "Web search"
    assert_includes response.body, "Live response"
    assert_includes response.body, "Use custom tool"
    assert_includes response.body, "name=\"ai_playground[tool_key]\""
    assert_equal 1, response.body.scan(/>Batch items</).size
    assert_equal 3, response.body.scan(/name="ai_playground\[batch_items\]\[\]"/).size
    assert_equal 2, response.body.scan(/data-controller="ai-playground-form"/).size
    assert_includes response.body, "data-ai-playground-form-require-batch-value"
    assert_equal 4, response.body.scan(/change-&gt;ai-playground-form#refresh"/).size
    assert_includes File.read(Rails.root.join("app/javascript/controllers/ai_playground_form_controller.js")),
                    "new FormData(event.currentTarget)"
    assert_includes File.read(Rails.root.join("app/javascript/controllers/ai_playground_form_controller.js")),
                    "requireBatchValue"
  end

  test "ai calls table filters by status" do
    authenticate_for_admin!

    create_run!(status: "completed", operation: "generation")
    create_run!(status: "failed", operation: "generation")

    get "/admin/screens/ai_calls/table", params: { run_status: "failed" }

    assert_response :success
    assert_includes response.body, "run_status=failed"
    refute_includes response.body, ">Run<"
    assert_includes response.body, ">Failed<"
    refute_includes response.body, ">Completed<"
  end

  test "ai calls chart plots a line of volume over time" do
    authenticate_for_admin!
    first = create_run!(status: "completed", operation: "generation", resolved_model: "calls-line-one")
    second = create_run!(status: "completed", operation: "generation", resolved_model: "calls-line-two")
    first.update!(created_at: 2.days.ago)
    second.update!(created_at: 1.day.ago)

    get "/admin/screens/ai_calls/chart"

    assert_response :success
    assert_includes response.body, "AI calls trend"
    assert_includes response.body, "data-flat-pack--chart-type-value=\"line\""
    assert_includes response.body, "&quot;curve&quot;:&quot;smooth&quot;"
    refute_includes response.body, "Calls by model"
    refute_includes response.body, "horizontal"
    filters = AdminScreens::RecordingStudioAICallsScreen.filters
    assert_includes filters.map(&:key), :group_by
    assert_equal %i[date_range group_by status], filters.first(3).map(&:key)

    get "/admin/screens/ai_calls"

    assert_response :success
    assert_includes response.body, "src=\"/admin/screens/ai_calls/chart\""
    assert_includes response.body, "AI Calls"
    assert_includes response.body, "name=\"group_by\""
  end

  test "ai calls chart accepts a grouping filter" do
    authenticate_for_admin!
    create_run!(status: "completed", operation: "generation")

    get "/admin/screens/ai_calls/chart", params: { group_by: "month" }

    assert_response :success
    assert_includes response.body, "AI calls trend"
    assert_includes response.body, "data-flat-pack--chart-type-value=\"line\""

    get "/admin/screens/ai_calls", params: { group_by: "week" }

    assert_response :success
    assert_includes response.body, "group_by=week"
    assert_select "input[name='group_by']", count: 1
  end

  test "ai calls defaults its date range to the last four weeks" do
    authenticate_for_admin!

    get "/admin/screens/ai_calls"

    assert_response :success
    assert_includes response.body, "value=\"last_4_weeks\""
    assert_includes response.body, "Tool key"
    assert_includes response.body, "name=\"group_by\""
    refute_includes response.body, ">Short name<"
    filters = AdminScreens::RecordingStudioAICallsScreen.filters
    assert_equal %i[date_range group_by status], filters.first(3).map(&:key)
  end

  test "ai calls chart marks increased failed and cancelled runs as unfavorable" do
    authenticate_for_admin!

    %w[failed cancelled].each do |status|
      create_run!(status: status, operation: "generation")

      get "/admin/screens/ai_calls/chart", params: { run_status: status }

      assert_response :success
      assert_includes response.body, "+100%"
      assert_includes response.body, "text-[var(--color-danger-background-color)]"
    end
  end

  test "ai calls applies a custom date range" do
    authenticate_for_admin!

    included_run = create_run!(status: "completed", operation: "generation", resolved_model: "date-range-included")
    excluded_run = create_run!(status: "failed", operation: "generation", resolved_model: "date-range-excluded")
    included_run.update!(created_at: 2.days.ago)
    excluded_run.update!(created_at: 2.months.ago)

    get "/admin/screens/ai_calls/table", params: {
      date_range_start: 3.days.ago.to_date.iso8601,
      date_range_end: Date.current.iso8601
    }

    assert_response :success
    assert_includes response.body, included_run.resolved_model
    refute_includes response.body, excluded_run.resolved_model
  end

  test "errors failed calls widget links to failed ai calls" do
    authenticate_for_admin!

    get AI_SECTION_PATH

    assert_response :success
    assert_includes response.body, "href=\"/admin/screens/ai_calls?run_status=failed\""
  end

  test "tool calls widget links to tool calls screen" do
    authenticate_for_admin!

    get AI_SECTION_PATH

    assert_response :success
    assert_includes response.body, "href=\"/admin/screens/tool_calls\""
  end

  test "registered custom tools widget and section link to the tools screen" do
    authenticate_for_admin!

    get AI_SECTION_PATH

    assert_response :success
    assert_includes response.body, "Custom tools"
    refute_includes response.body, "Current registry"
    assert_includes response.body, "href=\"/admin/screens/registered_custom_tools\""
    refute_includes response.body, "/recording_studio_ai/admin/custom_tools"
  end

  test "custom tools widget links to tool calls instead of engine admin" do
    authenticate_for_admin!
    run = create_run!(status: "completed", operation: "generation")
    run.custom_tool_invocations.create!(
      tool_key: "dummy_echo_tool",
      tool_version: 1,
      tool_name_snapshot: "Dummy Echo Tool",
      status: "completed",
      read_only: true,
      destructive: false,
      requires_confirmation: false,
      idempotent: true
    )

    get AI_SECTION_PATH

    assert_response :success
    refute_includes response.body, "/recording_studio_ai/admin/custom_tools"
    assert_includes response.body, "tool_key=dummy_echo_tool"
    assert_includes response.body, "/admin/screens/tool_calls"
  end

  test "ai metric widgets on the dashboard link to grouped screens" do
    authenticate_for_admin!

    get AI_SECTION_PATH

    assert_response :success
    assert_includes response.body, "AI run health"
    assert_includes response.body, "href=\"/admin/screens/ai_runs_health\""
    assert_includes response.body, "run_status=failed"
    assert_includes response.body, "stuck=1"
    assert_includes response.body, "date_range_preset=last_30_days"
    assert_includes response.body, "href=\"/admin/screens/provider_batches\""
    assert_includes response.body, "Failed runs"
    assert_includes response.body, "Stuck runs"
    assert_includes response.body, "Tokens by profile"
    assert_includes response.body, "Retry or fallback rate"
    assert_includes response.body, "Batches by status"
    widget_keys = AdminScreens::RecordingStudioAISection.widget_keys
    assert_includes widget_keys, "widgets.recording_studio_ai.failed_over_time"
    assert_includes widget_keys, "widgets.recording_studio_ai.stuck"
    assert_includes widget_keys, "widgets.recording_studio_ai.tokens_by_profile"
    assert_includes widget_keys, "widgets.recording_studio_ai.fallback_retry_rate"
    assert_includes widget_keys, "widgets.recording_studio_ai.batches_by_status"

    failed_options = widget_chart_options(response.body, "Failed runs")
    stuck_options = widget_chart_options(response.body, "Stuck runs")
    retry_options = widget_chart_options(response.body, "Retry or fallback rate")
    assert_equal false, failed_options.dig("xaxis", "labels", "show")
    assert_equal false, stuck_options.dig("xaxis", "labels", "show")
    assert_equal 2, retry_options.dig("yaxis", "decimalsInFloat")
  end

  test "failed runs chart window is the last 30 days" do
    authenticate_for_admin!
    inside = create_run!(status: "failed", operation: "generation", resolved_model: "failed-inside")
    inside.update_columns(created_at: 2.days.ago, error_category: "timeout")
    outside = create_run!(status: "failed", operation: "generation", resolved_model: "failed-outside")
    outside.update_columns(created_at: 40.days.ago, error_category: "timeout")

    controller = Object.new
    root = @root_recording
    controller.define_singleton_method(:current_root_recording) { root }
    dashboard = RecordingStudioAdmin::Context.new(current_actor: @user, controller: controller)
    window = RecordingStudioAI::Admin::MetricChart.window_params(dashboard)
    series = RecordingStudioAI::Admin::MetricRead.chart_series(
      "ai_runs.failed_over_time",
      admin_context: dashboard,
      kind: :timeseries_groups,
      group_by: :error_category,
      **window
    )
    dates = series.flat_map { |row| Array(row[:data] || row["data"]).map { |point| (point[:x] || point["x"]).to_s } }

    get AI_SECTION_PATH
    assert_response :success
    assert_equal :last_30_days, RecordingStudioAI::Admin::MetricChart::DEFAULT_WINDOW
    assert window[:start_at]
    assert window[:end_at]
    assert_includes dates, inside.created_at.to_date.iso8601
    refute_includes dates, outside.created_at.to_date.iso8601
    assert_equal false, widget_chart_options(response.body, "Failed runs").dig("xaxis", "labels", "show")
  end

  test "stuck runs chart window is the last 30 days" do
    authenticate_for_admin!
    create_run!(status: "running", operation: "generation", resolved_model: "stuck-inside")
      .update_columns(started_at: 2.hours.ago, created_at: 2.hours.ago)

    controller = Object.new
    root = @root_recording
    controller.define_singleton_method(:current_root_recording) { root }
    dashboard = RecordingStudioAdmin::Context.new(current_actor: @user, controller: controller)
    expected = RecordingStudioAI::Admin::MetricChart.window_params(dashboard)
    captured = nil
    reader = RecordingStudioAI::Admin::MetricRead
    singleton = class << reader; self; end
    original = reader.method(:chart_series)
    singleton.send(:define_method, :chart_series) do |identifier, **params|
      captured = params.merge(identifier: identifier)
      original.call(identifier, **params)
    end

    series = begin
      AdminScreens::RecordingStudioAIStuckWidget.series.call(dashboard)
    ensure
      singleton.send(:define_method, :chart_series, original)
    end
    dates = series.flat_map { |row| Array(row[:data] || row["data"]).map { |point| Date.iso8601((point[:x] || point["x"]).to_s) } }

    assert_equal "ai_runs.stuck_over_time", captured[:identifier]
    assert_equal expected[:start_at], captured[:start_at]
    assert_equal expected[:end_at], captured[:end_at]
    assert_equal :day, captured[:interval]
    assert dates.min >= expected[:start_at].to_date
    assert dates.max <= expected[:end_at].to_date
  end

  test "ai run health screen reads failed stuck tokens and retry metrics" do
    authenticate_for_admin!
    create_run!(status: "failed", operation: "generation", resolved_model: "health-fail", total_tokens: 9)
      .update_columns(error_category: "timeout", profile_key: "summary")
    create_run!(status: "running", operation: "generation", resolved_model: "health-stuck", total_tokens: 3)
      .update_columns(started_at: 2.hours.ago, created_at: 2.hours.ago)

    get "/admin/screens/ai_runs_health"

    assert_response :success
    assert_includes response.body, "AI run health"
    refute_includes response.body, "widgets.recording_studio_ai.stuck"
    refute_includes response.body, "widgets.recording_studio_ai.fallback_retry_rate"

    get "/admin/screens/ai_runs_health/chart"
    assert_response :success
    assert_includes response.body, "Failed runs"

    get "/admin/screens/ai_runs_health/table"
    assert_response :success
    assert_includes response.body, "summary"
    assert_includes response.body, "Profile"
  end

  test "ai run health screen lazy-loads chart and table without nested widgets" do
    authenticate_for_admin!

    assert_empty AdminScreens::RecordingStudioAIRunsHealthScreen.widget_keys

    get "/admin/screens/ai_runs_health"
    assert_response :success
    assert_includes response.body, 'id="screen-chart"'
    assert_includes response.body, 'id="screen-table"'
    refute_includes response.body, "/admin/screens/ai_runs_health/widgets/"
    refute_includes response.body, "recording-studio-admin-widget-screen-"

    get "/admin/screens/ai_runs_health/chart",
        headers: { "Turbo-Frame" => "screen-chart", "Sec-Fetch-Dest" => "empty" }
    assert_response :success
    assert_includes response.body, "Failed runs"

    get "/admin/screens/ai_runs_health/table",
        headers: { "Turbo-Frame" => "screen-table", "Sec-Fetch-Dest" => "empty" }
    assert_response :success
  end

  test "ai run health screen filters date range group by and profile on chart and table" do
    authenticate_for_admin!
    keep_profile = "keep-#{SecureRandom.hex(4)}"
    drop_profile_key = "drop-#{SecureRandom.hex(4)}"
    keep = create_run!(status: "failed", operation: "generation", resolved_model: "health-keep", total_tokens: 11)
    keep.update_columns(error_category: "timeout", profile_key: keep_profile, created_at: 2.days.ago)
    drop_profile = create_run!(status: "failed", operation: "generation", resolved_model: "health-other", total_tokens: 8)
    drop_profile.update_columns(error_category: "rate_limit", profile_key: drop_profile_key, created_at: 2.days.ago)
    drop_date = create_run!(status: "failed", operation: "generation", resolved_model: "health-old", total_tokens: 5)
    drop_date.update_columns(error_category: "timeout", profile_key: keep_profile, created_at: 8.weeks.ago)

    filters = AdminScreens::RecordingStudioAIRunsHealthScreen.filters
    assert_equal %i[date_range group_by profile], filters.first(3).map(&:key)
    assert_includes filters.map(&:key), :status
    assert_includes filters.map(&:key), :stuck

    get "/admin/screens/ai_runs_health"
    assert_response :success
    assert_includes response.body, "value=\"last_30_days\""
    assert_includes response.body, "name=\"group_by\""
    assert_includes response.body, "name=\"profile\""

    params = { profile: keep_profile, group_by: "day", date_range_preset: "last_4_weeks" }
    get "/admin/screens/ai_runs_health", params: params
    assert_response :success
    assert_includes response.body, "group_by=day"
    assert_includes response.body, "profile=#{keep_profile}"
    assert_includes response.body, "value=\"last_4_weeks\""

    get "/admin/screens/ai_runs_health/table", params: params
    assert_response :success
    assert_includes response.body, keep_profile
    assert_includes response.body, "11"
    refute_includes response.body, drop_profile_key
    refute_includes response.body, ">8<"

    get "/admin/screens/ai_runs_health/chart", params: params
    assert_response :success
    assert_equal 1, chart_series_total(response.body)
    assert_match(/text-5xl[^>]*>1</, response.body)
    day_points = Array(chart_series(response.body).first&.fetch("data", []))

    get "/admin/screens/ai_runs_health/chart", params: params.merge(group_by: "month")
    assert_response :success
    assert_equal 1, chart_series_total(response.body)
    month_points = Array(chart_series(response.body).first&.fetch("data", []))
    assert_operator day_points.length, :>, month_points.length
  end

  test "failed and stuck widgets deep-link to preselected health filters" do
    authenticate_for_admin!
    failed = create_run!(status: "failed", operation: "generation", resolved_model: "deep-fail", total_tokens: 6)
    failed.update_columns(error_category: "timeout", profile_key: "deep-fail-profile")
    stuck = create_run!(status: "running", operation: "generation", resolved_model: "deep-stuck", total_tokens: 3)
    stuck.update_columns(started_at: 2.hours.ago, created_at: 2.hours.ago, profile_key: "deep-stuck-profile")
    fresh = create_run!(status: "completed", operation: "generation", resolved_model: "deep-ok", total_tokens: 9)
    fresh.update_columns(profile_key: "deep-ok-profile")

    get AI_SECTION_PATH
    assert_response :success
    failed_href = response.body[%r{href="(/admin/screens/ai_runs_health\?[^"]*run_status=failed[^"]*)"}]
    stuck_href = response.body[%r{href="(/admin/screens/ai_runs_health\?[^"]*stuck=1[^"]*)"}]
    assert failed_href, "expected Failed runs widget to link to filtered health"
    assert stuck_href, "expected Stuck runs widget to link to filtered health"
    assert_includes failed_href, "date_range_preset=last_30_days"
    assert_includes stuck_href, "date_range_preset=last_30_days"

    get "/admin/screens/ai_runs_health", params: { run_status: "failed", date_range_preset: "last_30_days" }
    assert_response :success
    assert_includes response.body, "run_status=failed"
    assert_includes response.body, "value=\"last_30_days\""

    get "/admin/screens/ai_runs_health/table", params: { run_status: "failed", date_range_preset: "last_30_days" }
    assert_response :success
    assert_includes response.body, "deep-fail-profile"
    refute_includes response.body, "deep-ok-profile"
    refute_includes response.body, "deep-stuck-profile"

    get "/admin/screens/ai_runs_health", params: { stuck: "1", date_range_preset: "last_30_days" }
    assert_response :success
    assert_includes response.body, "stuck=1"
    assert_includes response.body, "value=\"last_30_days\""

    get "/admin/screens/ai_runs_health/table", params: { stuck: "1", date_range_preset: "last_30_days" }
    assert_response :success
    assert_includes response.body, "deep-stuck-profile"
    refute_includes response.body, "deep-fail-profile"
    refute_includes response.body, "deep-ok-profile"

    get "/admin/screens/ai_runs_health/chart", params: { stuck: "1", date_range_preset: "last_30_days", profile: "deep-stuck-profile" }
    assert_response :success
    assert_equal 1, chart_series_total(response.body)
  end

  test "ai run health failed count colours previous-period change by meaning" do
    authenticate_for_admin!
    current = RecordingStudioAdmin::Period.from_preset_key(:last_4_weeks)
    span_days = (current.end_date - current.start_date).to_i + 1
    previous_end = current.start_date - 1.day
    previous_start = previous_end - (span_days - 1).days
    profile = "delta-#{SecureRandom.hex(4)}"
    params = { date_range_preset: "last_4_weeks", profile: profile }

    more = create_run!(status: "failed", operation: "generation", resolved_model: "health-more")
    more.update_columns(error_category: "timeout", profile_key: profile, created_at: current.start_date.beginning_of_day + 1.hour)
    get "/admin/screens/ai_runs_health/chart", params: params
    assert_response :success
    assert_includes response.body, RecordingStudioAI::Copy.t("common.none")
    assert_includes response.body, RecordingStudioAI::Admin::RunsHealth::MUTED_CLASS

    prior = create_run!(status: "failed", operation: "generation", resolved_model: "health-prior")
    prior.update_columns(error_category: "timeout", profile_key: profile, created_at: previous_start.beginning_of_day + 1.hour)
    get "/admin/screens/ai_runs_health/chart", params: params
    assert_response :success
    assert_includes response.body, %(<span class="#{RecordingStudioAI::Admin::RunsHealth::MUTED_CLASS}">#{RecordingStudioAI::Copy.t("common.none")}</span>)

    extra = create_run!(status: "failed", operation: "generation", resolved_model: "health-extra")
    extra.update_columns(error_category: "timeout", profile_key: profile, created_at: current.start_date.beginning_of_day + 2.hours)
    get "/admin/screens/ai_runs_health/chart", params: params
    assert_response :success
    assert_includes response.body, "+100%"
    assert_includes response.body, RecordingStudioAI::Admin::RunsHealth::DANGER_CLASS

    extra.update_columns(created_at: previous_start.beginning_of_day + 2.hours)
    more.update_columns(created_at: previous_start.beginning_of_day + 3.hours)
    get "/admin/screens/ai_runs_health/chart", params: params
    assert_response :success
    assert_includes response.body, "-100%"
    assert_includes response.body, RecordingStudioAI::Admin::RunsHealth::SUCCESS_CLASS
  end

  test "ai metric widget counts match the screens they open" do
    authenticate_for_admin!
    create_run!(status: "failed", operation: "generation", resolved_model: "match-fail", total_tokens: 11)
      .update_columns(error_category: "timeout", profile_key: "match-profile")
    create_run!(status: "running", operation: "generation", resolved_model: "match-stuck", total_tokens: 4)
      .update_columns(started_at: 2.hours.ago, created_at: 2.hours.ago)
    RecordingStudioAI::Batch.create!(
      status: "failed",
      provider: "openai",
      model: "match-batch",
      root_recording_id: @root_recording.id,
      initiator_type: "User",
      initiator_id: @user.id,
      initiator_kind: "user",
      item_count: 1
    )

    controller = Object.new
    root = @root_recording
    controller.define_singleton_method(:current_root_recording) { root }
    dashboard = RecordingStudioAdmin::Context.new(current_actor: @user, controller: controller)

    stuck = RecordingStudioAI::Admin::MetricRead.scalar("ai_runs.stuck", admin_context: dashboard).to_i
    tokens = RecordingStudioAI::Admin::MetricRead.profile_token_rows(dashboard).sum(&:tokens)
    failed_window = RecordingStudioAI::Admin::MetricRead.window_sum(
      "ai_runs.failed_over_time",
      admin_context: dashboard
    ).to_i
    batches = Array(
      RecordingStudioAI::Admin::MetricRead.call("ai_batches.by_status", admin_context: dashboard).data
    ).sum { |row| (row[:value] || row["value"]).to_i }
    retry_rate = AdminScreens.metric_widget_value(
      AdminScreens::RecordingStudioAIMetricCards.card_for("ai_runs.fallback_retry_rate"),
      dashboard
    )

    get AI_SECTION_PATH
    assert_response :success
    assert_equal stuck.to_s, widget_metric_text(response.body, "Stuck runs")
    assert_includes widget_html(response.body, "Stuck runs"), "data-flat-pack--chart-series-value"
    tokens_widget = AdminScreens::RecordingStudioAITokensByProfileWidget.resolve(dashboard)
    failed_widget = AdminScreens::RecordingStudioAIFailedOverTimeWidget.resolve(dashboard)
    batches_widget = AdminScreens::RecordingStudioAIBatchesByStatusWidget.resolve(dashboard)
    retry_widget = AdminScreens::RecordingStudioAIFallbackRetryRateWidget.resolve(dashboard)
    stuck_widget = AdminScreens::RecordingStudioAIStuckWidget.resolve(dashboard)
    assert_equal stuck, stuck_widget.value
    assert_kind_of Numeric, stuck_widget.value
    assert_equal tokens, tokens_widget.value
    assert_kind_of Numeric, tokens_widget.value
    assert_equal failed_window, failed_widget.value
    assert_kind_of Numeric, failed_widget.value
    assert_equal batches, batches_widget.value
    assert_kind_of Numeric, batches_widget.value
    assert_equal retry_rate, retry_widget.value
    assert_kind_of Numeric, retry_widget.value
    assert_equal "%", retry_widget.metadata[:unit_label]
    assert_nil stuck_widget.metadata[:unit_label]
    assert_equal tokens_widget.value.to_s, widget_metric_text(response.body, "Tokens by profile")
    assert_equal failed_widget.value.to_s, widget_metric_text(response.body, "Failed runs")
    assert_equal batches_widget.value.to_s, widget_metric_text(response.body, "Batches by status")
    assert_equal retry_widget.value.to_s, widget_metric_text(response.body, "Retry or fallback rate")

    get "/admin/screens/ai_runs_health"
    assert_response :success
    refute_includes response.body, "widgets.recording_studio_ai.stuck"
    refute_includes response.body, "widgets.recording_studio_ai.fallback_retry_rate"

    get "/admin/screens/ai_runs_health/table"
    assert_response :success
    assert_includes response.body, "match-profile"
    assert_includes response.body, "11"

    get "/admin/screens/ai_runs_health/chart"
    assert_response :success
    assert_equal failed_window, chart_series_total(response.body)
    assert_includes response.body,
                    %(<p class="text-5xl font-bold leading-none text-(--surface-content-color)">#{failed_window}</p>)

    get "/admin/screens/provider_batches/chart"
    assert_response :success
    assert_equal batches, batches_chart_total(response.body)
    assert_includes response.body,
                    %(<p class="text-5xl font-bold leading-none text-(--surface-content-color)">#{batches}</p>)
  end

  test "provider batches screen lists jobs for the current root" do
    authenticate_for_admin!
    RecordingStudioAI::Batch.create!(
      status: "completed",
      provider: "openai",
      model: "dummy-echo-batch",
      root_recording_id: @root_recording.id,
      initiator_type: "User",
      initiator_id: @user.id,
      initiator_kind: "user",
      item_count: 3,
      failed_item_count: 1,
      total_tokens: 90
    )

    get "/admin/screens/provider_batches"
    assert_response :success
    assert_includes response.body, "Provider batches"

    get "/admin/screens/provider_batches/chart"
    assert_response :success
    assert_includes response.body, "Batches by status"

    get "/admin/screens/provider_batches/table"
    assert_response :success
    assert_includes response.body, "dummy-echo-batch"
    refute_includes response.body, "provider_batch_id"
    refute_includes response.body, "error_message"
  end

  test "provider batches table filters by model and renders expires as a timestamp" do
    authenticate_for_admin!
    RecordingStudioAI::Batch.create!(
      status: "completed",
      provider: "openai",
      model: "keep-this-model",
      expires_at: 2.days.from_now,
      root_recording_id: @root_recording.id,
      initiator_type: "User",
      initiator_id: @user.id,
      initiator_kind: "user",
      item_count: 1
    )
    RecordingStudioAI::Batch.create!(
      status: "failed",
      provider: "openai",
      model: "drop-this-model",
      root_recording_id: @root_recording.id,
      initiator_type: "User",
      initiator_id: @user.id,
      initiator_kind: "user",
      item_count: 1
    )

    get "/admin/screens/provider_batches"
    assert_response :success
    assert_includes response.body, "name=\"model\""

    get "/admin/screens/provider_batches/table", params: { model: "keep-this-model" }
    assert_response :success
    assert_includes response.body, "keep-this-model"
    refute_includes response.body, "drop-this-model"
    assert_includes response.body, 'data-controller="flat-pack--timestamp"'
  end

  test "provider batches chart uses the same filtered scope as the table" do
    authenticate_for_admin!
    RecordingStudioAI::Batch.create!(
      status: "completed",
      provider: "openai",
      model: "keep-this-model",
      root_recording_id: @root_recording.id,
      initiator_type: "User",
      initiator_id: @user.id,
      initiator_kind: "user",
      item_count: 1
    )
    RecordingStudioAI::Batch.create!(
      status: "failed",
      provider: "openai",
      model: "drop-this-model",
      root_recording_id: @root_recording.id,
      initiator_type: "User",
      initiator_id: @user.id,
      initiator_kind: "user",
      item_count: 1
    )
    old = RecordingStudioAI::Batch.create!(
      status: "completed",
      provider: "openai",
      model: "keep-this-model",
      root_recording_id: @root_recording.id,
      initiator_type: "User",
      initiator_id: @user.id,
      initiator_kind: "user",
      item_count: 1
    )
    old.update_columns(created_at: 6.weeks.ago)

    get "/admin/screens/provider_batches/chart", params: { model: "keep-this-model" }
    assert_response :success
    assert_equal 2, batches_chart_total(response.body)
    assert_match(/text-5xl[^>]*>2</, response.body)

    get "/admin/screens/provider_batches/chart", params: {
      model: "keep-this-model",
      status: "completed",
      start_date: 1.week.ago.to_date.iso8601,
      end_date: Date.current.iso8601
    }
    assert_response :success
    assert_equal 1, batches_chart_total(response.body)
    assert_match(/text-5xl[^>]*>1</, response.body)
  end

  test "provider batches table matches the site-wide by_status chart" do
    authenticate_for_admin!
    other_root = ensure_root_recording!(Workspace.create!(name: "Other #{SecureRandom.hex(4)}"))
    RecordingStudioAI::Batch.create!(
      status: "failed",
      provider: "openai",
      model: "other-root-batch",
      root_recording_id: other_root.id,
      initiator_type: "User",
      initiator_id: @user.id,
      initiator_kind: "user",
      item_count: 2
    )
    old = RecordingStudioAI::Batch.create!(
      status: "completed",
      provider: "openai",
      model: "older-than-four-weeks",
      root_recording_id: @root_recording.id,
      initiator_type: "User",
      initiator_id: @user.id,
      initiator_kind: "user",
      item_count: 1
    )
    old.update_columns(created_at: 6.weeks.ago)

    get "/admin/screens/provider_batches/table"
    assert_response :success
    assert_includes response.body, "other-root-batch"
    assert_includes response.body, "older-than-four-weeks"
  end

  test "ai section widgets count runs from every root" do
    authenticate_for_admin!
    range = AdminScreens::RecordingStudioAIWidgets.trailing_weeks_range(weeks_back: 4)
    before = RecordingStudioAI::Run.where(created_at: range).count
    other_root = ensure_root_recording!(Workspace.create!(name: "Other #{SecureRandom.hex(4)}"))
    RecordingStudioAI::Run.create!(
      operation: "generation",
      status: "completed",
      resolved_model: "other-root-call",
      root_recording_id: other_root.id,
      context_recording_id: other_root.id,
      initiator_type: "User",
      initiator_id: @user.id,
      initiator_kind: "user"
    )

    get AI_SECTION_PATH
    assert_response :success
    calls_widget = AdminScreens::RecordingStudioAIAICallsWindowsWidget.resolve(admin_dashboard_context)
    assert_equal before + 1, calls_widget.value
    assert_kind_of Numeric, calls_widget.value
    assert_equal calls_widget.value.to_s,
                 widget_metric_text(response.body, "AI calls")
  end

  test "ai calls web search filter keeps only searched calls" do
    authenticate_for_admin!
    searched = create_run!(
      status: "completed",
      operation: "generation",
      resolved_model: "web-search-model",
      web_search_used: true
    )
    create_run!(
      status: "completed",
      operation: "generation",
      resolved_model: "plain-model",
      web_search_used: false
    )

    get "/admin/screens/ai_calls/table", params: { web_search: "1" }

    assert_response :success
    assert_includes response.body, "web-search-model"
    refute_includes response.body, "plain-model"
    assert_includes response.body, searched.resolved_model
  end

  test "ai calls error category filter keeps only that category" do
    authenticate_for_admin!
    create_run!(status: "failed", operation: "generation", resolved_model: "rate-limited-model")
      .update_columns(error_category: "rate_limited")
    create_run!(status: "failed", operation: "generation", resolved_model: "timeout-model")
      .update_columns(error_category: "timeout")

    get "/admin/screens/ai_calls/table", params: { error_category: "rate_limited" }

    assert_response :success
    assert_includes response.body, "rate-limited-model"
    refute_includes response.body, "timeout-model"
  end

  test "ai calls stuck filter matches the ai_runs.stuck metric" do
    authenticate_for_admin!
    threshold = RecordingStudioAI.configuration.stuck_run_threshold
    create_run!(status: "running", operation: "generation", resolved_model: "stuck-running-model")
      .update_columns(started_at: Time.current - threshold - 1.minute)
    create_run!(status: "pending", operation: "generation", resolved_model: "stuck-pending-model")
      .update_columns(started_at: nil, created_at: Time.current - threshold - 1.minute)
    create_run!(status: "running", operation: "generation", resolved_model: "fresh-running-model")
      .update_columns(started_at: Time.current)
    create_run!(status: "failed", operation: "generation", resolved_model: "old-failed-model")
      .update_columns(started_at: Time.current - threshold - 1.hour)

    get "/admin/screens/ai_calls/table", params: { stuck: "1", start_date: 1.year.ago.to_date.iso8601 }

    assert_response :success
    assert_includes response.body, "stuck-running-model"
    assert_includes response.body, "stuck-pending-model"
    refute_includes response.body, "fresh-running-model"
    refute_includes response.body, "old-failed-model"
  end

  test "ai calls run_status filter applies every selected status" do
    filter = AdminScreens::RecordingStudioAICallsScreen.filters.find { |definition| definition.key == :status }
    relation = filter.apply(RecordingStudioAI::Run.all, %w[pending running], nil)

    assert_includes relation.to_sql, "IN ('pending', 'running')"
    assert_includes filter.apply(RecordingStudioAI::Run.all, "failed", nil).to_sql, "= 'failed'"
  end

  test "registered prompts widget and section link to the prompts screen" do
    authenticate_for_admin!
    create_run!(
      status: "completed",
      operation: "generation",
      prompt_key: "summarize_text",
      prompt_version: 1,
      prompt_name_snapshot: "Text Summary"
    )

    get AI_SECTION_PATH

    assert_response :success
    assert_includes response.body, "Registered prompts"
    assert_includes response.body, "Registered Prompts"
    assert_includes response.body, "href=\"/admin/screens/registered_prompts\""
    assert_includes response.body, "Text Summary"
    assert_includes response.body, "prompt=summarize_text"
  end

  test "registered providers and models widgets and section links appear on the dashboard" do
    authenticate_for_admin!
    create_run!(
      status: "completed",
      operation: "generation",
      resolved_provider: "openai",
      resolved_model: "gpt-5"
    )

    get AI_SECTION_PATH

    assert_response :success
    assert_includes response.body, "Registered providers"
    assert_includes response.body, "Registered models"
    assert_includes response.body, "Registered Providers"
    assert_includes response.body, "Registered Models"
    assert_includes response.body, "href=\"/admin/screens/registered_providers\""
    assert_includes response.body, "href=\"/admin/screens/registered_models\""
    assert_includes response.body, "href=\"/admin/screens/profiles\""
    assert_includes response.body, "openai"
    assert_includes response.body, "GPT-5"
  end

  test "profiles screen lists generative and decision models" do
    authenticate_for_admin!

    rows = AdminScreens::RecordingStudioAIWidgets.profile_rows(nil)
    low = rows.select { |row| row.profile == "low" }
    assert_equal(
      [
        ["openai", "gpt-5-mini", "Generative", 1, false],
        ["gemini", "gemini-2.5-flash", "Generative", 2, false],
        ["openai", "gpt-6-luna", "Generative", 3, false],
        ["openai", "gpt-6-astra", "—", 4, false],
        ["typesafe", "jev-latest", "Decision", 5, false]
      ],
      low.map { |row| [row.provider, row.model, row.kind, row.position, row.default_profile] }
    )
    medium = rows.select { |row| row.profile == "medium" }
    assert medium.all?(&:default_profile)
    assert_equal "gpt-5", medium.find { |row| row.kind == "Generative" && row.provider == "openai" }.model
    assert_equal "Decision", medium.find { |row| row.model == "jev-latest" }.kind
    high = rows.select { |row| row.profile == "high" }
    assert_equal %w[gpt-5-pro gemini-2.5-pro gpt-6-luna gpt-6-astra jev-latest], high.map(&:model)
    assert_equal ["Generative", "Generative", "Generative", "—", "Decision"], high.map(&:kind)
    refute high.any?(&:default_profile)

    get "/admin/screens/profiles"

    assert_response :success
    assert_includes response.body, "Profiles"
    assert_includes response.body, "Generative and decision models"
    assert_includes response.body, "src=\"/admin/screens/profiles/table\""
    assert_includes response.body, "name=\"kind\""
    assert_includes response.body, "name=\"profile\""
    assert_includes response.body, "name=\"provider\""
    assert_includes response.body, "name=\"model\""
    assert_includes response.body, "value=\"Generative\""
    assert_includes response.body, "value=\"Decision\""
    assert_includes response.body, "value=\"jev-latest\""

    get "/admin/screens/profiles/table"

    assert_response :success
    assert_includes response.body, "gpt-5-mini"
    assert_includes response.body, "gpt-5-pro"
    assert_includes response.body, "gemini-2.5-flash"
    assert_includes response.body, "gemini-2.5-pro"
    assert_includes response.body, "jev-latest"
    assert_includes response.body, "Generative"
    assert_includes response.body, "Decision"
    assert_includes response.body, "registered_models?provider=typesafe"
    assert_includes response.body, "Whether this model writes replies or answers questions."

    original_profiles = RecordingStudioAI.configuration.profiles.deep_dup
    RecordingStudioAI.configuration.profiles = {
      custom: [
        { provider: :openai, model: "gpt-5", capabilities: %i[generation decision] },
        { provider: :typesafe, model: "jev-latest", capabilities: %i[decision_choice] },
        { provider: :openai, model: "missing-model" }
      ],
      empty: []
    }
    classified = AdminScreens::RecordingStudioAIWidgets.profile_rows(nil)
    assert_equal ["Generative, Decision", "Decision", "—", "—"], classified.map(&:kind)
    assert_equal [1, 2, 3, nil], classified.map(&:position)
    assert_equal "missing-model", classified[2].model
    assert_equal "—", classified[3].model
    both = AdminScreens::RecordingStudioAIWidgets::ProfileRow.new(
      "custom", false, 1, "openai", "gpt-5", "Generative, Decision"
    )
    assert AdminScreens::RecordingStudioAIWidgets.profile_row_has_kind?(both, "Generative")
    assert AdminScreens::RecordingStudioAIWidgets.profile_row_has_kind?(both, "Decision")
  ensure
    RecordingStudioAI.configuration.profiles = original_profiles if defined?(original_profiles) && original_profiles
  end

  test "profiles screen filters by kind profile provider and model" do
    authenticate_for_admin!

    get "/admin/screens/profiles/table", params: { kind: "Decision" }

    assert_response :success
    assert_includes response.body, "jev-latest"
    refute_includes response.body, "gpt-5-mini"
    refute_includes response.body, "gemini-2.5-flash"
    refute_includes response.body, "gpt-5-pro"

    get "/admin/screens/profiles/table", params: { profile: "high" }

    assert_response :success
    assert_includes response.body, "gpt-5-pro"
    refute_includes response.body, "gpt-5-mini"
    refute_includes response.body, "gemini-2.5-flash"

    get "/admin/screens/profiles/table", params: { provider: "typesafe" }

    assert_response :success
    assert_includes response.body, "jev-latest"
    refute_includes response.body, "gpt-5-mini"
    refute_includes response.body, "gemini-2.5-pro"

    get "/admin/screens/profiles/table", params: { model: "gpt-5-mini" }

    assert_response :success
    assert_includes response.body, "gpt-5-mini"
    refute_includes response.body, "jev-latest"
    refute_includes response.body, "gemini-2.5-flash"

    get "/admin/screens/profiles/table", params: { kind: "Decision", profile: "low", provider: "typesafe", model: "jev-latest" }

    assert_response :success
    assert_includes response.body, "jev-latest"
    assert_includes response.body, ">low<"
    refute_includes response.body, ">medium<"
    refute_includes response.body, "gpt-5-mini"

    get "/admin/screens/profiles", params: { kind: "Decision", profile: "low" }

    assert_response :success
    assert_includes response.body, "value=\"Decision\""
    assert_includes response.body, "value=\"low\""
  end

  test "profiles kind filter still matches when common.decision is translated" do
    authenticate_for_admin!

    I18nBackendIsolation.with_snapshot do
      I18n.available_locales = I18n.available_locales | [:zz]
      I18n.backend.store_translations(:zz, {
                                        recording_studio: {
                                          ai: {
                                            common: {
                                              generative: "Génératif",
                                              decision: "Décision"
                                            }
                                          }
                                        }
                                      })

      I18n.with_locale(:zz) do
        get "/admin/screens/profiles/table", params: { kind: "Decision" }

        assert_response :success
        assert_includes response.body, "jev-latest"
        assert_includes response.body, "Décision"
        refute_includes response.body, "gpt-5-mini"
      end
    end
  end

  test "registered providers screen lists every configured provider" do
    authenticate_for_admin!
    create_run!(
      status: "completed",
      operation: "generation",
      resolved_provider: "openai",
      resolved_model: "gpt-5"
    )

    get "/admin/screens/registered_providers"

    assert_response :success
    assert_includes response.body, "Registered providers"
    assert_includes response.body, "src=\"/admin/screens/registered_providers/table\""

    get "/admin/screens/registered_providers/table"

    assert_response :success
    assert_includes response.body, "openai"
    assert_includes response.body, "gemini"
    assert_includes response.body, "OpenAI"
    assert_includes response.body, "Gemini"
    assert_includes response.body, "flat-pack--chart"
    assert_includes response.body, "ai_calls?"
    assert_includes response.body, "provider=openai"
    assert_includes response.body, "date_range_preset=last_30_days"
    assert_includes response.body, "registered_models?"
    assert_includes response.body, "Registered models for openai"
    refute_includes response.body, "Show file"
    refute_includes response.body, "Starter file"
    refute_includes response.body, "class MyProvider"
    refute_includes response.body, "MY_PROVIDER_API_KEY"
  end

  test "registered models screen lists every registered model definition" do
    authenticate_for_admin!
    create_run!(
      status: "completed",
      operation: "generation",
      resolved_provider: "openai",
      resolved_model: "gpt-5"
    )

    get "/admin/screens/registered_models"

    assert_response :success
    assert_includes response.body, "Registered models"
    assert_includes response.body, "src=\"/admin/screens/registered_models/table\""

    get "/admin/screens/registered_models/table"

    assert_response :success
    assert_includes response.body, "gpt-5"
    assert_includes response.body, "openai"
    assert_includes response.body, "gemini-2.5-flash"
    assert_includes response.body, "Temperature"
    assert_includes response.body, "Verbosity"
    assert_includes response.body, "Reasoning"
    assert_includes response.body, "flat-pack--chart"
    assert_includes response.body, "provider=openai"
    assert_includes response.body, "model=gpt-5"
    assert_includes response.body, "date_range_preset=last_30_days"
    refute_includes response.body, "API model"
    refute_includes response.body, "Calls (30d)"
  end

  test "registered models screen can filter to one provider" do
    authenticate_for_admin!

    get "/admin/screens/registered_models", params: { provider: "openai" }

    assert_response :success
    assert_includes response.body, "value=\"openai\""

    get "/admin/screens/registered_models/table", params: { provider: "openai" }

    assert_response :success
    assert_includes response.body, "gpt-5"
    assert_includes response.body, "openai"
    refute_includes response.body, "gemini-2.5-flash"
    refute_includes response.body, ">gemini<"
  end

  test "registered prompts screen shows chart and table metrics" do
    # On the 28th of a 31-day month, last_4_weeks is also this month (Admin labels "This month").
    travel_to Time.utc(2026, 10, 15, 12) do
    authenticate_for_admin!
    create_run!(
      status: "completed",
      operation: "generation",
      prompt_key: "summarize_text",
      prompt_version: 1,
      prompt_name_snapshot: "Text Summary",
      latency_ms: 420,
      input_tokens: 120,
      output_tokens: 80
    )
    create_run!(
      status: "failed",
      operation: "generation",
      prompt_key: "summarize_text",
      prompt_version: 1,
      prompt_name_snapshot: "Text Summary",
      latency_ms: 800,
      input_tokens: 200,
      output_tokens: 40
    )

    get "/admin/screens/registered_prompts"

    assert_response :success
    assert_includes response.body, "Registered prompts"
    assert_includes response.body, "value=\"last_4_weeks\""
    assert_includes response.body, "Success rate"
    assert_includes response.body, "Error rate"
    assert_includes response.body, "Average duration"
    assert_includes response.body, "Avg input"
    assert_includes response.body, "Avg output"

    get "/admin/screens/registered_prompts/chart"

    assert_response :success
    assert_includes response.body, "Prompt call volume"
    assert_includes response.body, "Text Summary"
    assert_includes response.body, "Text Analysis"
    assert_includes response.body, "Osaka Weather"
    assert_includes response.body, "analyze_text"
    assert_includes response.body, "osaka_weather"
    assert_includes response.body, "summarize_text"
    assert_match(/text-5xl[^>]*>2</, response.body)
    assert_includes response.body, "+100%"
    assert_includes response.body, "Last 4 weeks"
    refute_includes response.body, ">0%</span>"

    get "/admin/screens/registered_prompts/table"

    assert_response :success
    assert AdminScreens::RecordingStudioAIRegisteredPromptsScreen.table.show_columns_button?
    refute_includes AdminScreens::RecordingStudioAIRegisteredPromptsScreen.table.default_column_keys, :key
    assert_includes response.body, "Choose table columns"
    assert_select "th", text: /\AKey/, count: 0
    assert_select "th", text: /Registered by/
    assert_includes response.body, "Text Summary"
    assert_includes response.body, "Avg input"
    assert_includes response.body, "Avg output"
    assert_includes response.body, ">160<"
    assert_includes response.body, ">60<"
    assert_select "a.flat-pack-link[data-modal-id='registered-prompt-definition-summarize_text-1']",
                  text: /Text Summary/
    assert_select "button[data-modal-id='registered-prompt-definition-summarize_text-1']", count: 0
    assert_includes response.body, "Prompt Key"
    assert_includes response.body, "Registered by"
    assert_includes response.body, "Host"
    refute_includes response.body, ">Prompt</dt>"
    refute_includes response.body, "class=\"grid gap-4 text-sm\""
    assert_includes response.body, "fp-card"
    assert_includes response.body, "data-background=\"default\""
    assert_includes response.body, "System Prompt"
    assert_includes response.body, "User Prompt"
    assert_includes response.body, "Creates a concise summary of supplied text"
    assert_includes response.body, "Produce a concise factual summary."
    assert_includes response.body, "Summarize this text:"
    assert_includes response.body, "#000000"

    get "/admin/screens/registered_prompts/table", params: { columns: %w[name key] }

    assert_response :success
    assert_select "th", text: /\APrompt Key/
    end
  end

  test "registered prompts screen includes unused registered prompts" do
    authenticate_for_admin!
    unused_prompt_key = "unused_prompt_#{SecureRandom.hex(4)}"
    unused_prompt_name = "Unused Prompt #{unused_prompt_key}"
    RecordingStudioAI.prompts.register(
      owner: "Host",
      key: unused_prompt_key.to_sym,
      version: 1,
      name: unused_prompt_name,
      description: "An unused registered prompt for admin coverage.",
      inputs: [],
      messages: [{ role: :user, content: "Unused prompt content" }],
      defaults: { profile: :low, purpose: "unused_prompt" }
    )

    get "/admin/screens/registered_prompts/chart"

    assert_response :success
    assert_includes response.body, unused_prompt_name

    get "/admin/screens/registered_prompts/table"

    assert_response :success
    assert_includes response.body, unused_prompt_name

    unused_prompt_row = AdminScreens::RecordingStudioAIWidgets.prompt_rows(
      RecordingStudioAdmin::Context.new(
        params: {},
        current_actor: @user,
        controller: self
      )
    ).find { |row| row.key == unused_prompt_key }
    assert_equal 0, unused_prompt_row.calls
    assert_equal 0.0, unused_prompt_row.success_rate
    assert_equal 0.0, unused_prompt_row.error_rate
    assert_equal "No data", unused_prompt_row.average_duration
    assert_equal "No data", unused_prompt_row.average_input_tokens
    assert_equal "No data", unused_prompt_row.average_output_tokens
  end

  test "registered custom tools screen shows definition and execution metrics" do
    authenticate_for_admin!

    get "/admin/screens/registered_custom_tools"

    assert_response :success
    assert_includes response.body, "Registered custom tools"
    assert_includes response.body, "Cost class"
    assert_includes response.body, "Calls"
    refute_includes response.body, "Calls today"
    assert_includes response.body, "Success rate"
    assert_includes response.body, "Error rate"
    assert_includes response.body, "Average duration"
  end

  test "registered custom tools screen includes unused registered tools" do
    authenticate_for_admin!
    unused_tool_key = "unused_tool_#{SecureRandom.hex(4)}"
    unused_tool_name = "Unused Tool #{unused_tool_key}"
    RecordingStudioAI.tools.register(**DUMMY_TOOLS.first.merge(key: unused_tool_key, name: unused_tool_name))

    get "/admin/screens/registered_custom_tools/table"

    assert_response :success
    assert_includes response.body, unused_tool_name

    unused_tool_row = AdminScreens::RecordingStudioAIWidgets.custom_tool_rows(
      RecordingStudioAdmin::Context.new(
        params: {},
        current_actor: @user,
        controller: self
      )
    ).find { |row| row.key == unused_tool_key }
    assert_equal 0.0, unused_tool_row.success_rate
    assert_equal 0.0, unused_tool_row.error_rate
    assert_equal "No data", unused_tool_row.average_duration
  end

  test "registered custom tool opens its definition in a modal" do
    authenticate_for_admin!

    get "/admin/screens/registered_custom_tools/table"

    assert_response :success
    assert_includes response.body, "Dummy Echo Tool"
    assert_select "a.flat-pack-link[data-modal-id='custom-tool-definition-dummy_echo_tool-1']",
                  text: /Dummy Echo Tool/
    assert_select "button[data-modal-id='custom-tool-definition-dummy_echo_tool-1']", count: 0
    assert_includes response.body, "data-controller=\"flat-pack--modal\""
    refute_includes response.body, "class=\"grid gap-4 text-sm\""
    refute_includes response.body, "md:grid-cols-2"
    assert_includes response.body, "fp-card"
    assert_includes response.body, "data-background=\"default\""
    assert_includes response.body, "data-fp-card-padding=\"md\""
    assert_includes response.body, "Description"
    assert_includes response.body, "Use when"
    assert_includes response.body, "Do not use when"
    assert_includes response.body, "Returns"
    assert_includes response.body, "Executor"
    assert_includes response.body, "Safety"
    assert_includes response.body, "Echoes input text with lightweight context metadata"
    assert_match(
      /Description.*Use when.*Do not use when.*Returns.*Executor.*Safety/m,
      response.body
    )
    assert_includes response.body, "#000000"
    refute_includes response.body, "Parameters"
    refute_includes response.body, "Repeated argument digests"

    get "/recording_studio_ai/admin/custom_tools/dummy_echo_tool/versions/1"

    assert_response :not_found
  end

  test "registered custom tools default reliability metrics to the last four weeks" do
    authenticate_for_admin!

    get "/admin/screens/registered_custom_tools"

    assert_response :success
    assert_includes response.body, "value=\"last_4_weeks\""
  end

  test "tool calls defaults its date range to the last four weeks" do
    authenticate_for_admin!

    get "/admin/screens/tool_calls"

    assert_response :success
    assert_includes response.body, "value=\"last_4_weeks\""
    filters = AdminScreens::RecordingStudioAIToolCallsScreen.filters
    assert_equal %i[date_range group_by tool_key], filters.first(3).map(&:key)
    assert_equal %i[run_id status prompt], filters.drop(3).map(&:key)
    assert_equal RecordingStudioAI::CustomToolInvocation::STATUSES.values,
           filters.find { |filter| filter.key == :status }.allowed_values
    assert_equal %i[created_at tool_key prompt status latency_ms],
                 AdminScreens::RecordingStudioAIToolCallsScreen.table.default_column_keys
    assert_includes AdminScreens::RecordingStudioAIToolCallsScreen.table.columns.map(&:key), :requires_confirmation
    assert_includes AdminScreens::RecordingStudioAIToolCallsScreen.table.columns.map(&:key), :read_only
    assert_includes AdminScreens::RecordingStudioAIToolCallsScreen.table.columns.map(&:key), :destructive
    assert_includes AdminScreens::RecordingStudioAIToolCallsScreen.table.columns.map(&:key), :error_code
    assert AdminScreens::RecordingStudioAIToolCallsScreen.table.show_columns_button?
    assert_equal "This tool run's id.",
                 AdminScreens::RecordingStudioAIToolCallsScreen.table.columns.find { |column| column.key == :id }.header_tooltip
  end

  test "admin tables explain headers in everyday language" do
    screens = [
      AdminScreens::RecordingStudioAICallsScreen,
      AdminScreens::RecordingStudioAIToolCallsScreen,
      AdminScreens::RecordingStudioAIRegisteredCustomToolsScreen,
      AdminScreens::RecordingStudioAIRegisteredPromptsScreen,
      AdminScreens::RecordingStudioAIAttemptsScreen,
      AdminScreens::RecordingStudioAIEstimatedSpendScreen,
      AdminScreens::RecordingStudioAICallsByProviderModelScreen,
      AdminScreens::RecordingStudioAIRegisteredProvidersScreen,
      AdminScreens::RecordingStudioAIRegisteredModelsScreen,
      AdminScreens::RecordingStudioAIProfilesScreen,
      AdminScreens::RecordingStudioAIRunsHealthScreen
    ]

    screens.each do |screen|
      screen.table.columns.each do |column|
        tooltip = column.header_tooltip.to_s
        assert tooltip.present?, "#{screen.name} column #{column.key} needs a header tooltip"
        refute_match(/invocation|milliseconds|identifier/i, tooltip)
      end
    end

    authenticate_for_admin!

    {
      "ai_calls" => "How the call ended.",
      "tool_calls" => "Which tool ran.",
      "registered_custom_tools" => "What this tool is for.",
      "registered_prompts" => "Typical size of what we send.",
      "attempts" => "How this try ended.",
      "estimated_spend" => "Size of what we sent.",
      "calls_by_provider_model" => "Who we asked.",
      "registered_providers" => "Whether keys are set so it can run.",
      "registered_models" => "How wild the answers can get.",
      "profiles" => "Whether this model writes replies or answers questions."
    }.each do |key, phrase|
      get "/admin/screens/#{key}/table"

      assert_response :success, "expected #{key} table to render"
      assert_includes response.body, phrase
    end
  end

  test "ai call tool-call count links to that run's tool calls" do
    authenticate_for_admin!
    selected_run = create_run!(status: "completed", operation: "generation")
    other_run = create_run!(status: "completed", operation: "generation")
    selected_run.custom_tool_invocations.create!(
      tool_key: "selected_tool",
      tool_version: 1,
      status: "completed",
      read_only: true,
      destructive: false,
      requires_confirmation: false,
      idempotent: true
    )
    other_run.custom_tool_invocations.create!(
      tool_key: "other_tool",
      tool_version: 1,
      status: "completed",
      read_only: true,
      destructive: false,
      requires_confirmation: false,
      idempotent: true
    )
    selected_run.update_column(:custom_tool_invocation_count, 1)
    other_run.update_column(:custom_tool_invocation_count, 1)

    get "/admin/screens/ai_calls/table"

    assert_response :success
    tool_calls_href = response.body[%r{href="(/admin/screens/tool_calls\?[^"]*run_id=#{selected_run.id}[^"]*)"}]
    assert tool_calls_href, "expected a Tool calls link for the selected run"
    assert_includes tool_calls_href, "run_id=#{selected_run.id}"

    get "/admin/screens/tool_calls/table", params: { run_id: selected_run.id }

    assert_response :success
    assert_includes response.body, "selected_tool"
    refute_includes response.body, "other_tool"
  end

  test "registered tool mini chart preserves the selected date range for matching ai calls" do
    authenticate_for_admin!
    RecordingStudioAI.tools.register(**DUMMY_TOOLS.first) unless RecordingStudioAI.tools.fetch("dummy_echo_tool", version: 1)
    matching_run = create_run!(status: "completed", operation: "generation", resolved_model: "matching-tool-run")
    other_run = create_run!(status: "completed", operation: "generation", resolved_model: "other-tool-run")
    matching_run.custom_tool_invocations.create!(tool_key: "dummy_echo_tool", tool_version: 1, status: "completed", read_only: true, destructive: false, requires_confirmation: false, idempotent: true)
    other_run.custom_tool_invocations.create!(tool_key: "other_tool", tool_version: 1, status: "completed", read_only: true, destructive: false, requires_confirmation: false, idempotent: true)

    start_date = 3.days.ago.to_date
    end_date = Date.current
    get "/admin/screens/registered_custom_tools/table", params: {
      start_date: start_date.iso8601,
      end_date: end_date.iso8601
    }

    assert_response :success
    assert_includes response.body, "flat-pack--chart-series-value"
    assert_includes response.body, "start_date=#{start_date.iso8601}"
    assert_includes response.body, "end_date=#{end_date.iso8601}"
    assert_includes response.body, "custom_tool_key=dummy_echo_tool"
    chart_payload = response.body.match(/custom_tool_key=dummy_echo_tool[^>]*>.*?data-flat-pack--chart-series-value="([^"]+)"/m).captures.first
    assert_equal 4, chart_payload.scan(/&quot;x&quot;/).size

    get "/admin/screens/ai_calls/table", params: {
      start_date: start_date.iso8601,
      end_date: end_date.iso8601,
      custom_tool_key: "dummy_echo_tool"
    }

    assert_response :success
    assert_includes response.body, "matching-tool-run"
    refute_includes response.body, "other-tool-run"
  end

  test "ai call attempt count links to attempts filtered and ordered by sequence" do
    authenticate_for_admin!
    selected_run = create_run!(status: "completed", operation: "generation")
    other_run = create_run!(status: "completed", operation: "generation")
    selected_run.attempts.create!(sequence: 2, kind: "retry", status: "completed", model: "selected-second")
    selected_run.attempts.create!(sequence: 1, kind: "primary", status: "failed", model: "selected-first")
    other_run.attempts.create!(sequence: 1, kind: "primary", status: "completed", model: "other-attempt")
    selected_run.update_column(:attempt_count, 2)
    other_run.update_column(:attempt_count, 1)

    get "/admin/screens/ai_calls/table"

    assert_response :success
    attempts_href = response.body[%r{href="(/admin/screens/attempts\?[^"]*run_id=#{selected_run.id}[^"]*)"}]
    assert attempts_href, "expected an Attempts link for the selected run"
    assert_includes attempts_href, "run_id=#{selected_run.id}"
    assert_includes response.body, "Tool calls"

    get "/admin/screens/attempts/table", params: { run_id: selected_run.id }

    assert_response :success
    assert_includes response.body, "selected-first"
    assert_includes response.body, "selected-second"
    refute_includes response.body, "other-attempt"
    assert_operator response.body.index("selected-first"), :<, response.body.index("selected-second")
  end

  test "attempts defaults to four weeks and filters by provider and kind" do
    authenticate_for_admin!
    openai_run = create_run!(status: "completed", operation: "generation")
    google_run = create_run!(status: "completed", operation: "generation")
    openai_run.attempts.create!(sequence: 1, kind: "retry", status: "completed", provider: "openai", model: "attempt-openai-retry")
    google_run.attempts.create!(sequence: 1, kind: "primary", status: "completed", provider: "google", model: "attempt-google-primary")

    get "/admin/screens/attempts"

    assert_response :success
    assert_includes response.body, "value=\"last_4_weeks\""
    assert_includes response.body, "attempt_status"
    assert_includes response.body, "provider"
    assert_includes response.body, "name=\"group_by\""
    assert_includes response.body, "name=\"prompt\""
    assert_includes response.body, "name=\"model\""
    assert_includes response.body, "name=\"min_tokens\""
    assert_includes response.body, "name=\"max_tokens\""
    assert_includes response.body, "name=\"error_code\""

    get "/admin/screens/attempts/table", params: { provider: "openai", kind: "retry" }

    assert_response :success
    assert_includes response.body, "attempt-openai-retry"
    refute_includes response.body, "attempt-google-primary"
  end

  test "attempts table shows prompt and hides ai call sequence and kind by default" do
    authenticate_for_admin!
    run = create_run!(
      status: "completed",
      operation: "generation",
      prompt_key: "attempt-prompt",
      prompt_name_snapshot: "Attempt Prompt"
    )
    run.attempts.create!(
      sequence: 1,
      kind: "primary",
      status: "completed",
      provider: "openai",
      model: "attempt-prompt-model",
      total_tokens: 250,
      error_code: nil
    )

    get "/admin/screens/attempts/table"

    assert_response :success
    assert_includes response.body, "Attempt Prompt"
    assert_includes response.body, "Prompt"
    assert_select "th", text: /Created/
    assert_select "th", text: /\APrompt/
    assert_select "th", text: /\ATools/
    assert_select "th", text: /\AStatus/
    assert_select "th", text: /\AAI call/, count: 0
    assert_select "th", text: /\ASequence/, count: 0
    assert_select "th", text: /\AKind/, count: 0
    assert_select "th", text: /\AError code/, count: 0
    assert_select "input[name='columns[]'][value='error_code']", count: 0
  end

  test "attempts shows error code only when status is filtered to failed" do
    authenticate_for_admin!
    run = create_run!(status: "failed", operation: "generation", prompt_name_snapshot: "Failed Attempt Prompt")
    run.attempts.create!(
      sequence: 1,
      kind: "primary",
      status: "failed",
      provider: "openai",
      model: "failed-attempt-model",
      error_code: "rate_limit"
    )

    get "/admin/screens/attempts/table", params: { attempt_status: "failed" }

    assert_response :success
    assert_select "th", text: /\AError code/
    assert_select "input[name='columns[]'][value='error_code']"
    assert_includes response.body, "rate_limit"
  end

  test "attempts table filters by prompt model tokens and error code" do
    authenticate_for_admin!
    matching_run = create_run!(
      status: "completed",
      operation: "generation",
      prompt_key: "matching-attempt-prompt",
      prompt_name_snapshot: "Matching Attempt Prompt"
    )
    other_run = create_run!(
      status: "completed",
      operation: "generation",
      prompt_key: "other-attempt-prompt",
      prompt_name_snapshot: "Other Attempt Prompt"
    )
    matching_run.attempts.create!(
      sequence: 1,
      kind: "primary",
      status: "failed",
      provider: "openai",
      model: "matching-attempt-model",
      total_tokens: 500,
      error_code: "rate_limit"
    )
    other_run.attempts.create!(
      sequence: 1,
      kind: "primary",
      status: "completed",
      provider: "openai",
      model: "other-attempt-model",
      total_tokens: 50,
      error_code: "timeout"
    )

    get "/admin/screens/attempts/table", params: {
      prompt: "matching-attempt-prompt",
      model: "matching-attempt-model",
      min_tokens: 100,
      max_tokens: 1000,
      error_code: "rate_limit"
    }

    assert_response :success
    assert_includes response.body, "matching-attempt-model"
    assert_includes response.body, "Matching Attempt Prompt"
    refute_includes response.body, "other-attempt-model"
    refute_includes response.body, "Other Attempt Prompt"
  end

  test "attempts table shows tool names used on that try" do
    authenticate_for_admin!
    matching_run = create_run!(status: "completed", operation: "generation")
    other_run = create_run!(status: "completed", operation: "generation")
    matching_attempt = matching_run.attempts.create!(
      sequence: 1,
      kind: "primary",
      status: "completed",
      provider: "openai",
      model: "attempt-with-tools"
    )
    other_run.attempts.create!(
      sequence: 1,
      kind: "primary",
      status: "completed",
      provider: "openai",
      model: "attempt-without-tools"
    )
    matching_attempt.requested_custom_tool_invocations.create!(
      run: matching_run,
      tool_key: "dummy_echo_tool",
      tool_version: 1,
      tool_name_snapshot: "Dummy Echo Tool",
      status: "completed",
      read_only: true,
      destructive: false,
      requires_confirmation: false,
      idempotent: true
    )
    matching_attempt.requested_custom_tool_invocations.create!(
      run: matching_run,
      tool_key: "dummy_summary_tool",
      tool_version: 1,
      tool_name_snapshot: "Dummy Summary Tool",
      status: "completed",
      read_only: true,
      destructive: false,
      requires_confirmation: false,
      idempotent: true
    )

    get "/admin/screens/attempts/table"

    assert_response :success
    assert_includes response.body, "Dummy Echo Tool"
    assert_includes response.body, "Dummy Summary Tool"
    refute_includes response.body, "dummy_echo_tool"
    refute_includes response.body, "dummy_summary_tool"
    assert_select "th", text: /\ATools/
  end

  test "attempts chart stacks volume by kind and accepts a grouping filter" do
    authenticate_for_admin!
    run = create_run!(status: "completed", operation: "generation")
    run.attempts.create!(sequence: 1, kind: "primary", status: "failed", provider: "openai", model: "attempt-chart-primary")
    run.attempts.create!(sequence: 2, kind: "retry", status: "completed", provider: "openai", model: "attempt-chart-retry")
    run.attempts.create!(sequence: 3, kind: "fallback", status: "completed", provider: "google", model: "attempt-chart-fallback")
    run.attempts.create!(sequence: 4, kind: "continuation", status: "completed", provider: "openai", model: "attempt-chart-continuation")

    get "/admin/screens/attempts/chart", params: { group_by: "day" }

    assert_response :success
    assert_includes response.body, "Attempts by kind"
    assert_includes response.body, "1st attempt"
    refute_includes response.body, ">Primary<"
    assert_includes response.body, "Retry"
    assert_includes response.body, "Fallback"
    assert_includes response.body, "After tools"
    assert_includes response.body, "&quot;stacked&quot;:true"

    get "/admin/screens/attempts", params: { group_by: "month" }

    assert_response :success
    assert_includes response.body, "group_by=month"
    assert_select "input[name='group_by']", count: 1
  end

  test "attempts chart includes zero-count days across the selected period" do
    authenticate_for_admin!
    run = create_run!(status: "cancelled", operation: "generation")
    start_date = 3.days.ago.to_date
    end_date = Date.current
    first_attempt = run.attempts.create!(
      sequence: 1,
      kind: "primary",
      status: "cancelled",
      provider: "openai",
      model: "attempt-chart-first-day"
    )
    last_attempt = run.attempts.create!(
      sequence: 2,
      kind: "primary",
      status: "cancelled",
      provider: "openai",
      model: "attempt-chart-last-day"
    )
    first_attempt.update_columns(created_at: start_date.noon, updated_at: start_date.noon)
    last_attempt.update_columns(created_at: end_date.noon, updated_at: end_date.noon)

    get "/admin/screens/attempts/chart", params: {
      start_date: start_date.iso8601,
      end_date: end_date.iso8601,
      group_by: "day",
      attempt_status: "cancelled"
    }

    assert_response :success
    chart_html = CGI.unescapeHTML(response.body)
    (start_date..end_date).each do |date|
      expected_count = [ start_date, end_date ].include?(date) ? 1 : 0
      assert_includes chart_html, %("x":"#{date.strftime('%b %-d')}","y":#{expected_count})
    end
  end

  test "attempts chart marks increased retries and failures as unfavorable" do
    authenticate_for_admin!
    run = create_run!(status: "completed", operation: "generation")
    run.attempts.create!(sequence: 1, kind: "retry", status: "failed", provider: "openai", model: "attempt-unfavorable")

    get "/admin/screens/attempts/chart", params: { kind: "retry" }

    assert_response :success
    assert_includes response.body, "+100%"
    assert_includes response.body, "text-[var(--color-danger-background-color)]"

    get "/admin/screens/attempts/chart", params: { attempt_status: "failed" }

    assert_response :success
    assert_includes response.body, "+100%"
    assert_includes response.body, "text-[var(--color-danger-background-color)]"
  end

  test "retry rate by model widget links to attempts" do
    authenticate_for_admin!

    get AI_SECTION_PATH

    assert_response :success
    assert_includes response.body, "Retry rate by model"
    assert_includes response.body, "href=\"/admin/screens/attempts\""
  end

  test "retry rate by model ranks the top three models by retried run share" do
    create_run!(status: "completed", operation: "generation", resolved_model: "retry-rate-100").update_column(:retry_count, 1)

    2.times.with_index do |index|
      create_run!(status: "completed", operation: "generation", resolved_model: "retry-rate-50").update_column(:retry_count, index.zero? ? 1 : 0)
    end
    4.times.with_index do |index|
      create_run!(status: "completed", operation: "generation", resolved_model: "retry-rate-25").update_column(:retry_count, index.zero? ? 1 : 0)
    end
    create_run!(status: "completed", operation: "generation", resolved_model: "retry-rate-0").update_column(:retry_count, 0)

    rows = AdminScreens::RecordingStudioAIWidgets.retry_rate_by_model_rows(
      RecordingStudioAI::Run.where(root_recording_id: @root_recording.id)
    )

    assert_equal [["retry-rate-100", 100.0], ["retry-rate-50", 50.0], ["retry-rate-25", 25.0]], rows
  end

  test "retry rate by model widget treats increased retries as unfavorable" do
    authenticate_for_admin!
    current_run = create_run!(status: "completed", operation: "generation", resolved_model: "retry-widget-current")
    previous_run = create_run!(status: "completed", operation: "generation", resolved_model: "retry-widget-previous")
    current_run.update_columns(retry_count: 10_000, created_at: 1.day.ago)
    previous_run.update_columns(retry_count: 1, created_at: 45.days.ago)

    now = Time.current
    current = RecordingStudioAI::Run.where(created_at: 30.days.ago..now).sum(:retry_count)
    previous = RecordingStudioAI::Run.where(created_at: 60.days.ago..30.days.ago).sum(:retry_count)
    change = AdminScreens::RecordingStudioAIWidgets.percentage_change_label(current: current, previous: previous)

    get AI_SECTION_PATH

    assert_response :success
    card = widget_html(response.body, "Retry rate by model")
    retry_widget = AdminScreens::RecordingStudioAIRetryRateByModelWidget.resolve(admin_dashboard_context)
    assert_equal current, retry_widget.value
    assert_kind_of Numeric, retry_widget.value
    assert_nil retry_widget.metadata[:unit_label]
    assert_includes card, ">#{retry_widget.value}<"
    assert_includes card, change
    assert_includes card, "text-[var(--color-danger-background-color)]" if current > previous
  end

  test "tool calls table filters by status" do
    authenticate_for_admin!

    run = create_run!(status: "completed", operation: "generation")
    run.custom_tool_invocations.create!(
      tool_key: "completed_tool",
      tool_version: 1,
      status: "completed",
      read_only: true,
      destructive: false,
      requires_confirmation: false,
      idempotent: true
    )
    run.custom_tool_invocations.create!(
      tool_key: "failed_tool",
      tool_version: 1,
      status: "failed",
      read_only: true,
      destructive: false,
      requires_confirmation: false,
      idempotent: true
    )

    get "/admin/screens/tool_calls/table", params: { tool_status: "failed" }

    assert_response :success
    assert_includes response.body, "tool_status=failed"
    assert_includes response.body, "failed_tool"
    refute_includes response.body, "completed_tool"
  end

  test "tool calls table filters by prompt" do
    authenticate_for_admin!

    matching_run = create_run!(status: "completed", operation: "generation", prompt_key: "matching-prompt", prompt_name_snapshot: "Matching prompt")
    other_run = create_run!(status: "completed", operation: "generation", prompt_key: "other-prompt", prompt_name_snapshot: "Other prompt")
    matching_run.custom_tool_invocations.create!(tool_key: "matching_prompt_tool", tool_version: 1, status: "completed", read_only: true, destructive: false, requires_confirmation: false, idempotent: true)
    other_run.custom_tool_invocations.create!(tool_key: "other_prompt_tool", tool_version: 1, status: "completed", read_only: true, destructive: false, requires_confirmation: false, idempotent: true)

    get "/admin/screens/tool_calls/table", params: { prompt: "matching-prompt" }

    assert_response :success
    assert_includes response.body, "matching_prompt_tool"
    assert_includes response.body, "Matching prompt"
    refute_includes response.body, "other_prompt_tool"
    refute_includes response.body, "Other prompt"
  end

  test "tool calls chart accepts a grouping filter" do
    authenticate_for_admin!

    get "/admin/screens/tool_calls/chart", params: { group_by: "month" }

    assert_response :success
    assert_includes response.body, "Custom tool calls trend"
  end

  test "tool calls chart marks increased denied, failed, and rejected calls as unfavorable" do
    authenticate_for_admin!
    run = create_run!(status: "completed", operation: "generation")

    %w[denied failed rejected].each do |status|
      run.custom_tool_invocations.create!(
        tool_key: "#{status}_tool",
        tool_version: 1,
        status: status,
        read_only: true,
        destructive: false,
        requires_confirmation: false,
        idempotent: true
      )

      get "/admin/screens/tool_calls/chart", params: { tool_status: status }

      assert_response :success
      assert_includes response.body, "+100%"
      assert_includes response.body, "text-[var(--color-danger-background-color)]"
    end
  end

  test "dashboard widgets pass numeric values and unit metadata" do
    authenticate_for_admin!
    create_run!(
      status: "completed",
      operation: "generation",
      resolved_model: "spend-decimal",
      total_tokens: 3432,
      latency_ms: 1800
    )
    context = admin_dashboard_context
    spend = AdminScreens::RecordingStudioAIEstimatedSpendWidget
    decimal = BigDecimal("3432.5")

    widgets = AdminScreens::RecordingStudioAIWidgets
    original_scope = widgets.method(:site_runs_scope)
    decimal_relation = spend_sum_relation(decimal)
    widgets.define_singleton_method(:site_runs_scope) { |*_args, **| decimal_relation }
    begin
      assert_equal decimal, spend.value.call(context)
      assert_instance_of BigDecimal, spend.value.call(context)
    ensure
      widgets.define_singleton_method(:site_runs_scope) do |*args, **kwargs, &block|
        original_scope.call(*args, **kwargs, &block)
      end
    end
    assert_equal "$", spend.metadata.call(context)[:unit_prefix]
    assert_equal "ms", AdminScreens::RecordingStudioAISlowCallsWidget.metadata.call(context)[:unit_label]
    assert_equal "ms", AdminScreens::RecordingStudioAIPromptP90LatencyWidget.metadata.call(context)[:unit_label]

    resolved_spend = spend.resolve(context)
    raw_spend = AdminScreens::RecordingStudioAIWidgets.site_runs_scope(context)
                                                     .where(created_at: 30.days.ago..Time.current)
                                                     .where.not(total_tokens: nil)
                                                     .sum(:total_tokens)
    assert_equal raw_spend, resolved_spend.value
    assert_equal raw_spend.class, resolved_spend.value.class
    assert_kind_of Numeric, resolved_spend.value
    assert_equal "$", resolved_spend.metadata[:unit_prefix]

    slow = AdminScreens::RecordingStudioAISlowCallsWidget.resolve(context)
    prompt = AdminScreens::RecordingStudioAIPromptP90LatencyWidget.resolve(context)
    assert_kind_of Integer, slow.value
    assert_kind_of Integer, prompt.value
    assert_equal "ms", slow.metadata[:unit_label]
    assert_equal "ms", prompt.metadata[:unit_label]

    [
      AdminScreens::RecordingStudioAIAICallsWindowsWidget,
      AdminScreens::RecordingStudioAIToolCallsWidget,
      AdminScreens::RecordingStudioAICallsByProviderModelWidget,
      AdminScreens::RecordingStudioAIErrorsFailedCallsWidget,
      AdminScreens::RecordingStudioAIRetryRateByModelWidget
    ].each do |widget|
      resolved = widget.resolve(context)
      assert_kind_of Numeric, resolved.value, widget.key
      assert_nil resolved.metadata[:unit_label], widget.key
      assert_nil resolved.metadata[:unit_prefix], widget.key
    end
  end

  test "estimated spend widget links to estimated spend screen" do
    authenticate_for_admin!

    get AI_SECTION_PATH

    assert_response :success
    assert_includes response.body, "href=\"/admin/screens/estimated_spend\""
    assert_includes response.body, "Calls by provider/model"
    assert_includes response.body, "Estimated token usage"
    widget_keys = AdminScreens::RecordingStudioAISection.widget_keys
    assert_operator widget_keys.index("widgets.recording_studio_ai.calls_by_provider_model"),
                    :<,
                    widget_keys.index("widgets.recording_studio_ai.estimated_spend")
    assert_operator widget_keys.index("widgets.recording_studio_ai.prompt_p90_latency"),
                    :<,
                    widget_keys.index("widgets.recording_studio_ai.slow_calls")
    calls_at = response.body.index(">Calls by provider/model</h3>")
    tokens_at = response.body.index(">Estimated token usage</h3>")
    assert calls_at, "expected Calls by provider/model on the dashboard"
    assert tokens_at, "expected Estimated token usage on the dashboard"
    assert_operator calls_at, :<, tokens_at
    prompt_p90_at = response.body.index(">AI Prompt P90 latency</h3>")
    response_p90_at = response.body.index(">AI Response P90 latency</h3>")
    assert prompt_p90_at, "expected AI Prompt P90 latency on the dashboard"
    assert response_p90_at, "expected AI Response P90 latency on the dashboard"
    assert_operator prompt_p90_at, :<, response_p90_at
  end

  test "calls by provider model screen bars models by default" do
    authenticate_for_admin!
    create_run!(
      status: "completed",
      operation: "generation",
      resolved_provider: "openai",
      resolved_model: "calls-screen-one"
    )
    create_run!(
      status: "completed",
      operation: "generation",
      resolved_provider: "google",
      resolved_model: "calls-screen-two"
    )

    get "/admin/screens/calls_by_provider_model"

    assert_response :success
    assert_includes response.body, "Calls by provider/model"
    assert_includes response.body, "src=\"/admin/screens/calls_by_provider_model/chart\""
    filters = AdminScreens::RecordingStudioAICallsByProviderModelScreen.filters
    assert_equal %i[date_range group_by provider], filters.first(3).map(&:key)
    group_by = filters.find { |filter| filter.key == :group_by }
    assert_equal :model, group_by.options[:default]
    assert_equal :model, group_by.normalize({})
    assert_equal :provider, group_by.normalize(group_by: "provider")
    assert_includes filters.map(&:key), :prompt
    assert_includes filters.map(&:key), :status
    assert_includes filters.map(&:key), :model
    provider_filter = filters.find { |filter| filter.key == :provider }
    model_filter = filters.find { |filter| filter.key == :model }
    assert_equal AdminScreens::RecordingStudioAIWidgets.registered_provider_keys,
                 provider_filter.allowed_values
    assert_equal AdminScreens::RecordingStudioAIWidgets.registered_model_keys,
                 model_filter.allowed_values
    refute_includes provider_filter.allowed_values, "google"
    refute_includes model_filter.allowed_values, "calls-screen-one"

    get "/admin/screens/calls_by_provider_model/chart"

    assert_response :success
    assert_includes response.body, "Calls by model"
    assert_includes response.body, "calls-screen-one"
    assert_includes response.body, "calls-screen-two"
    assert_includes response.body, "horizontal"

    get "/admin/screens/calls_by_provider_model/chart", params: { group_by: "provider" }

    assert_response :success
    assert_includes response.body, "Calls by provider"
    assert_includes response.body, "openai"
    assert_includes response.body, "google"
  end

  test "calls by provider model widget links to its screen" do
    authenticate_for_admin!

    get AI_SECTION_PATH

    assert_response :success
    assert_includes response.body, "href=\"/admin/screens/calls_by_provider_model\""
  end

  test "estimated token usage defaults to the last four weeks" do
    authenticate_for_admin!

    get "/admin/screens/estimated_spend"

    assert_response :success
    assert_includes response.body, "Estimated token usage"
    assert_select "input[value='Last 4 weeks']", minimum: 1
    filters = AdminScreens::RecordingStudioAIEstimatedSpendScreen.filters
    refute_includes filters.map(&:key), :group_by
    assert_includes filters.map(&:key), :prompt
    assert_equal %i[created_at prompt_name_snapshot status resolved_provider resolved_model total_tokens input_tokens output_tokens],
                 AdminScreens::RecordingStudioAIEstimatedSpendScreen.table.default_column_keys
    assert_includes AdminScreens::RecordingStudioAIEstimatedSpendScreen.table.columns.map(&:key), :id
  end

  test "estimated token usage chart bars every model in range" do
    authenticate_for_admin!
    create_run!(
      status: "completed",
      operation: "generation",
      resolved_model: "token-bar-one",
      total_tokens: 400
    )
    create_run!(
      status: "completed",
      operation: "generation",
      resolved_model: "token-bar-two",
      total_tokens: 900
    )

    get "/admin/screens/estimated_spend/chart"

    assert_response :success
    assert_includes response.body, "Token usage by model"
    assert_includes response.body, "token-bar-one"
    assert_includes response.body, "token-bar-two"
    assert_includes response.body, "horizontal"
    assert_match(/text-5xl[^>]*>1,?300</, response.body)
    refute_match(/text-5xl[^>]*>2</, response.body)
  end

  test "estimated spend treats decreased token usage as favorable" do
    assert_equal :down, AdminScreens::RecordingStudioAIEstimatedSpendScreen.summary.change_good_when
  end

  test "estimated spend table filters by model" do
    authenticate_for_admin!

    create_run!(
      status: "completed",
      operation: "generation",
      resolved_model: "gpt-5",
      resolved_provider: "openai",
      total_tokens: 1200,
      input_tokens: 700,
      output_tokens: 500
    )
    create_run!(
      status: "completed",
      operation: "generation",
      resolved_model: "gemini-2.5-pro",
      resolved_provider: "google",
      total_tokens: 900,
      input_tokens: 500,
      output_tokens: 400
    )

    get "/admin/screens/estimated_spend/table", params: { model: "gpt-5" }

    assert_response :success
    assert_includes response.body, "model=gpt-5"
    assert_includes response.body, "gpt-5"
    refute_includes response.body, "gemini-2.5-pro"
  end

  test "estimated spend table filters by status and token range" do
    authenticate_for_admin!

    create_run!(
      status: "completed",
      operation: "generation",
      resolved_model: "token-range-included",
      total_tokens: 1_500
    )
    create_run!(
      status: "failed",
      operation: "generation",
      resolved_model: "token-range-excluded-status",
      total_tokens: 1_500
    )
    create_run!(
      status: "completed",
      operation: "generation",
      resolved_model: "token-range-excluded-minimum",
      total_tokens: 500
    )

    get "/admin/screens/estimated_spend/table", params: {
      run_status: "completed",
      min_tokens: 1_000,
      max_tokens: 2_000
    }

    assert_response :success
    assert_includes response.body, "token-range-included"
    refute_includes response.body, "token-range-excluded-status"
    refute_includes response.body, "token-range-excluded-minimum"
  end

  test "estimated spend table filters by prompt" do
    authenticate_for_admin!

    create_run!(
      status: "completed",
      operation: "generation",
      prompt_key: "included-spend-prompt",
      prompt_name_snapshot: "Included spend prompt",
      resolved_model: "included-spend-model",
      total_tokens: 1_500
    )
    create_run!(
      status: "completed",
      operation: "generation",
      prompt_key: "excluded-spend-prompt",
      prompt_name_snapshot: "Excluded spend prompt",
      resolved_model: "excluded-spend-model",
      total_tokens: 1_500
    )

    get "/admin/screens/estimated_spend/table", params: { prompt: "included-spend-prompt" }

    assert_response :success
    assert_includes response.body, "Included spend prompt"
    assert_includes response.body, "included-spend-model"
    refute_includes response.body, "Excluded spend prompt"
    refute_includes response.body, "excluded-spend-model"
  end

  test "ai calls p90 latency widget links to latency by model" do
    authenticate_for_admin!

    get AI_SECTION_PATH

    assert_response :success
    assert_includes response.body, "AI Response P90 latency"
    assert_includes response.body, "href=\"/admin/screens/latency_by_model\""
  end

  test "ai responses table shows hashed run ids and prompt names" do
    authenticate_for_admin!
    run = create_run!(
      status: "completed",
      operation: "generation",
      prompt_key: "osaka-weather",
      prompt_name_snapshot: "Osaka Weather"
    )
    attempt = run.attempts.create!(
      sequence: 1,
      kind: "primary",
      status: "completed",
      provider: "openai",
      model: "gpt-test",
      started_at: Time.current,
      completed_at: Time.current
    )
    RecordingStudioAI::Response.create!(
      attempt: attempt,
      response_type: "generation",
      provider: "openai",
      model: "gpt-test",
      complete: true,
      byte_size: 24,
      finish_reason: "stop",
      content_text: "sunny",
      expires_at: 7.days.from_now
    )

    get "/admin/screens/recording_studio_ai_responses/table"

    assert_response :success
    assert_includes response.body, "##{run.id}"
    assert_includes response.body, "Osaka Weather"
    assert_includes response.body, "Prompt name"
    column_keys = AdminScreens::RecordingStudioAIResponsesScreen.table.columns.map(&:key)
    assert_includes column_keys, :prompt_name
    refute_includes column_keys, :response_type
    refute_includes column_keys, :finish_reason
    refute_includes column_keys, :byte_size
    filters = AdminScreens::RecordingStudioAIResponsesScreen.filters.map(&:key)
    assert_equal %i[date_range provider model], filters.first(3)
    refute_includes filters, :type
    refute_includes filters, :finish
  end

  test "prompt p90 latency widget links to latency by prompt" do
    authenticate_for_admin!

    get AI_SECTION_PATH

    assert_response :success
    assert_includes response.body, "AI Prompt P90 latency"
    assert_includes response.body, "href=\"/admin/screens/latency_by_prompt\""
  end

  test "p90 latency uses the nearest-rank percentile" do
    assert_equal 900, AdminScreens::RecordingStudioAIWidgets.percentile_latency([100, 200, 300, 400, 500, 600, 700, 800, 900, 10_000], percentile: 0.9)
    assert_equal 0, AdminScreens::RecordingStudioAIWidgets.percentile_latency([], percentile: 0.9)
  end

  test "latency by model shows grouped P90 latency" do
    travel_to Time.utc(2026, 10, 15, 12) do
    authenticate_for_admin!

    [100, 200, 300, 400, 500, 600, 700, 800, 900, 10_000].each do |latency_ms|
      create_run!(status: "completed", operation: "generation", resolved_model: "p90-model", latency_ms: latency_ms)
    end

    get "/admin/screens/latency_by_model/table"

    assert_response :success
    assert_includes response.body, "p90-model"
    assert_includes response.body, ">900<"
    assert_includes response.body, "Median (ms)"
    assert_includes response.body, "Average (ms)"
    assert_includes response.body, "The model that served these calls."
    assert_includes response.body, "flat-pack--chart"
    assert_includes response.body, "ai_calls?"
    assert_includes response.body, "model=p90-model"
    assert_includes response.body, "date_range_preset=last_4_weeks"
    assert_includes response.body, "Daily call volume in this date range."
    assert_includes response.body, "Half of calls finished faster than this."
    assert_includes response.body, "Nine out of ten calls finished within this time."
    assert_includes response.body, "The blended wait if you mix every call together."
    assert_includes response.body, "The slowest call in this date range."

    get "/admin/screens/latency_by_model"

    assert_response :success
    assert_includes response.body, "value=\"last_4_weeks\""

    get "/admin/screens/latency_by_model/chart"

    assert_response :success
    assert_includes response.body, "Model P90 latency"
    assert_includes response.body, "P90 latency (ms)"
    assert_match(/text-5xl[^>]*>900</, response.body)
    assert_includes response.body, "+100%"
    assert_includes response.body, "Last 4 weeks"
    refute_includes response.body, ">0%</span>"
    end
  end

  test "latency by prompt shows grouped P90 latency" do
    travel_to Time.utc(2026, 10, 15, 12) do
    authenticate_for_admin!

    [100, 200, 300, 400, 500, 600, 700, 800, 900, 10_000].each do |latency_ms|
      create_run!(
        status: "completed",
        operation: "generation",
        prompt_key: "p90-prompt",
        prompt_name_snapshot: "P90 Prompt",
        latency_ms: latency_ms
      )
    end

    get "/admin/screens/latency_by_prompt/table"

    assert_response :success
    assert_includes response.body, "P90 Prompt"
    assert_includes response.body, ">900<"
    assert_includes response.body, "Median (ms)"
    assert_includes response.body, "flat-pack--chart"
    assert_includes response.body, "ai_calls?"
    assert_includes response.body, "prompt=p90-prompt"
    assert_includes response.body, "date_range_preset=last_4_weeks"
    assert_includes response.body, "The prompt these calls used."
    assert_includes response.body, "Daily call volume in this date range."

    get "/admin/screens/latency_by_prompt"

    assert_response :success
    assert_includes response.body, "value=\"last_4_weeks\""

    get "/admin/screens/latency_by_prompt/chart"

    assert_response :success
    assert_includes response.body, "Prompt P90 latency"
    assert_includes response.body, "P90 latency (ms)"
    assert_match(/text-5xl[^>]*>900</, response.body)
    assert_includes response.body, "+100%"
    assert_includes response.body, "Last 4 weeks"
    refute_includes response.body, ">0%</span>"
    end
  end

  test "latency by model mini chart follows the selected date range into ai calls" do
    authenticate_for_admin!
    matching_run = create_run!(
      status: "completed",
      operation: "generation",
      resolved_model: "latency-chart-model",
      latency_ms: 400
    )
    matching_run.update!(created_at: 2.days.ago)
    outside_run = create_run!(
      status: "completed",
      operation: "generation",
      resolved_model: "latency-chart-model",
      latency_ms: 500
    )
    outside_run.update!(created_at: 10.days.ago)

    start_date = 3.days.ago.to_date
    end_date = Date.current
    get "/admin/screens/latency_by_model/table", params: {
      date_range_preset: "last_4_weeks",
      start_date: start_date.iso8601,
      end_date: end_date.iso8601
    }

    assert_response :success
    assert_includes response.body, "latency-chart-model"
    assert_includes response.body, "flat-pack--chart-series-value"
    calls_href = response.body[%r{href="(/admin/screens/ai_calls\?[^"]*model=latency-chart-model[^"]*)"}m, 1]
    assert calls_href, "expected an AI Calls link for the model mini chart"
    assert_includes calls_href, "start_date=#{start_date.iso8601}"
    assert_includes calls_href, "end_date=#{end_date.iso8601}"
    refute_includes calls_href, "date_range_preset"
    chart_payload = response.body.match(/model=latency-chart-model[^>]*>.*?data-flat-pack--chart-series-value="([^"]+)"/m).captures.first
    assert_equal 4, chart_payload.scan(/&quot;x&quot;/).size
    assert_equal 1, chart_payload.scan(/&quot;y&quot;:1/).size
  end

  test "latency by prompt mini chart follows the selected date range into ai calls" do
    authenticate_for_admin!
    matching_run = create_run!(
      status: "completed",
      operation: "generation",
      prompt_key: "latency-chart-prompt",
      prompt_version: 1,
      prompt_name_snapshot: "Latency Chart Prompt",
      latency_ms: 400
    )
    matching_run.update!(created_at: 2.days.ago)

    start_date = 3.days.ago.to_date
    end_date = Date.current
    get "/admin/screens/latency_by_prompt/table", params: {
      start_date: start_date.iso8601,
      end_date: end_date.iso8601
    }

    assert_response :success
    assert_includes response.body, "Latency Chart Prompt"
    assert_includes response.body, "flat-pack--chart-series-value"
    assert_includes response.body, "start_date=#{start_date.iso8601}"
    assert_includes response.body, "end_date=#{end_date.iso8601}"
    assert_includes response.body, "prompt=latency-chart-prompt"
    chart_payload = response.body.match(/prompt=latency-chart-prompt[^>]*>.*?data-flat-pack--chart-series-value="([^"]+)"/m).captures.first
    assert_equal 4, chart_payload.scan(/&quot;x&quot;/).size
  end

  test "warnings screen is not registered" do
    authenticate_for_admin!

    get "/admin/screens/warnings"

    assert_response :not_found
  end

  test "ai calls table slowest filter orders by latency descending" do
    authenticate_for_admin!

    create_run!(
      status: "completed",
      operation: "generation",
      latency_ms: 7011,
      resolved_model: "latency-model-7011"
    )
    create_run!(
      status: "completed",
      operation: "generation",
      latency_ms: 9011,
      resolved_model: "latency-model-9011"
    )
    create_run!(
      status: "completed",
      operation: "generation",
      latency_ms: 8011,
      resolved_model: "latency-model-8011"
    )
    create_run!(
      status: "completed",
      operation: "generation",
      latency_ms: nil,
      resolved_model: "latency-model-nil"
    )

    get "/admin/screens/ai_calls/table", params: { slowest: "1" }

    assert_response :success
    assert_includes response.body, "slowest=1"

    # Model names can also appear in filter option lists; only compare order inside the table body.
    table_body = response.body[/<tbody\b.*?>.*?<\/tbody>/m]
    assert table_body, "expected ai calls table body in response"

    index_9011 = table_body.index("latency-model-9011")
    index_8011 = table_body.index("latency-model-8011")
    index_7011 = table_body.index("latency-model-7011")
    index_nil = table_body.index("latency-model-nil")

    assert index_9011, "expected to find highest-latency model row in response"
    assert index_8011, "expected to find middle-latency model row in response"
    assert index_7011, "expected to find lowest-latency model row in response"
    assert_operator index_9011, :<, index_8011
    assert_operator index_8011, :<, index_7011
    assert_nil index_nil, "expected nil-latency rows to be excluded when slowest filter is enabled"
  end

  private

  def authenticate_for_admin!
    grant_accessible!(recording: @root_recording, actor: @user, role: :view)
    sign_in @user
    patch "/recording_studio_root_switchable/v1/root_switch", params: {
      scope: "all_workspaces",
      root_switch: {
        root_recording_id: @root_recording.id,
        return_to: "/"
      }
    }
    follow_redirect!
  end

  def configuration_accessor_names
    RecordingStudioAI::Configuration.instance_methods(false).grep(/=\z/).map { |name| name.to_s.chomp("=") }
  end

  def chart_series_total(html)
    chart_series(html).sum do |row|
      Array(row["data"] || row[:data]).sum { |point| (point["y"] || point[:y]).to_i }
    end
  end

  def widget_html(html, title)
    document = Nokogiri::HTML(html)
    heading = document.css("h3").find { |node| node.text.strip == title }
    assert heading, "expected heading #{title}"
    chart_owner = heading.ancestors.find { |node| node.at_css("[data-flat-pack--chart-series-value]") }
    return chart_owner.to_html if chart_owner

    heading.ancestors.find { |node| node.name == "div" && node["class"].to_s.include?("space-y-4") }&.to_html ||
      heading.ancestors.find { |node| node.name == "div" && node["class"].to_s.include?("space-y") }&.to_html ||
      heading.parent.to_html
  end

  def batches_chart_total(html)
    series = chart_series(html).first
    Array(series && (series["data"] || series[:data])).sum(&:to_i)
  end

  def chart_series(html)
    match = html.match(/data-flat-pack--chart-series-value="([^"]+)"/)
    return [] unless match

    JSON.parse(CGI.unescapeHTML(match[1]))
  end

  def widget_chart_options(html, title)
    document = Nokogiri::HTML(html)
    heading = document.css("h3").find { |node| node.text.strip == title }
    assert heading, "expected heading #{title}"
    container = heading.ancestors.find { |node| node.at_css("[data-flat-pack--chart-options-value]") }
    chart = container&.at_css("[data-flat-pack--chart-options-value]")
    assert chart, "expected chart options on #{title}"
    JSON.parse(chart["data-flat-pack--chart-options-value"])
  end

  def admin_dashboard_context
    controller = Object.new
    root = @root_recording
    controller.define_singleton_method(:current_root_recording) { root }
    RecordingStudioAdmin::Context.new(current_actor: @user, controller: controller)
  end

  def spend_sum_relation(total)
    leaf = Object.new
    leaf.define_singleton_method(:sum) { |*| total }
    chain = Object.new
    chain.define_singleton_method(:not) { |*| leaf }
    relation = Object.new
    relation.define_singleton_method(:where) do |*args, **kwargs|
      args.empty? && kwargs.empty? ? chain : relation
    end
    relation
  end

  def widget_metric_text(html, title)
    document = Nokogiri::HTML(html)
    heading = document.css("h3").find { |node| node.text.strip == title }
    assert heading, "expected heading #{title}"
    container = heading.ancestors.find do |node|
      node.css("span").any? { |span| span["class"].to_s.include?("font-bold") && span.text.match?(/[\d%]/) }
    end
    span = container.css("span").find { |node| node["class"].to_s.include?("font-bold") && node.text.match?(/[\d%]/) }
    span.text.strip
  end

  def create_run!(status:, operation:, prompt_key: nil, prompt_name_snapshot: nil,
                  prompt_version: nil, resolved_model: nil, resolved_provider: nil,
                  total_tokens: nil, input_tokens: nil, output_tokens: nil, latency_ms: nil,
                  web_search_used: false)
    RecordingStudioAI::Run.create!(
      operation: operation,
      status: status,
      prompt_key: prompt_key,
      prompt_version: prompt_version,
      prompt_name_snapshot: prompt_name_snapshot,
      resolved_model: resolved_model,
      resolved_provider: resolved_provider,
      latency_ms: latency_ms,
      web_search_used: web_search_used,
      root_recording_id: @root_recording.id,
      context_recording_id: @root_recording.id,
      initiator_type: "User",
      initiator_id: @user.id,
      initiator_kind: "user",
      total_tokens: total_tokens,
      input_tokens: input_tokens,
      output_tokens: output_tokens
    )
  end
end
