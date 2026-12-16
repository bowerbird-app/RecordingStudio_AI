# frozen_string_literal: true

require "active_support/core_ext/integer/time"
require "active_support/core_ext/numeric/bytes"

module RecordingStudioAI
  class Configuration
    attr_accessor(
      :default_profile,
      :stuck_run_threshold,
      :authorization_handler,
      :providers,
      :allowed_provider_overrides,
      :allowed_attachment_content_types,
      :attribution_validator,
      :batch_synchronization_job,
      :batch_synchronization_interval,
      :admin_expensive_models,
      :admin_runs_scope,
      :admin_slow_call_threshold_ms,
      :admin_warning_thresholds,
      :custom_tool_confirmation_handler,
      :custom_tool_timeout,
      :cost_catalogs,
      :credit_prices,
      :credit_price_per,
      :minimum_credit_balance,
      :discovery_enabled,
      :execution_history_retention_period,
      :gemini_api_key,
      :gemini_client,
      :maximum_attempts,
      :maximum_attachment_bytes,
      :maximum_attachment_count,
      :maximum_attachment_total_bytes,
      :maximum_custom_tool_rounds,
      :maximum_custom_tool_arguments_size,
      :maximum_custom_tool_result_size,
      :maximum_provider_fallbacks,
      :maximum_profile_fallbacks,
      :maximum_retries_per_candidate,
      :maximum_retained_response_size,
      :maximum_decision_questions,
      :maximum_decision_state_characters,
      :maximum_decision_text_characters,
      :maximum_decision_characters,
      :instrumentation_enabled,
      :notification_namespace,
      :openai_api_key,
      :openai_client,
      :openai_webhook_secret,
      :webhook_batch_initiator,
      :profiles,
      :profile_fallbacks,
      :model_fallbacks,
      :request_timeout,
      :retry_backoff_base,
      :retry_backoff_max,
      :retry_jitter,
      :retry_random,
      :retry_sleeper,
      :response_sanitizer,
      :response_retention_period,
      :retain_responses,
      :stream_idle_timeout,
      :total_execution_timeout,
      :typesafe_api_key,
      :typesafe_client,
      :usage_handler,
      :usage_precheck,
      :raise_on_missing_migrations
    )
    attr_reader :layout

    def layout=(value)
      @layout = RecordingStudio::Layout.accept(value)
    end

    def initialize
      @layout = nil
      @default_profile = :medium
      @stuck_run_threshold = 15.minutes
      @authorization_handler = ->(**) { false }
      @usage_handler = nil
      @usage_precheck = nil
      @minimum_credit_balance = 1
      @credit_prices = {}
      @credit_price_per = {}
      @providers = {}
      install_shipped_providers
      @allowed_provider_overrides = []
      @discovery_enabled = false
      @attribution_validator = method(:validate_recording_attribution!)
      @batch_synchronization_job = "RecordingStudioAI::BatchSynchronizationJob"
      @batch_synchronization_interval = 1.minute
      @admin_expensive_models = []
      # nil lists runs on the current Admin root. A callable receives that
      # context and returns a RecordingStudioAI::Run relation.
      @admin_runs_scope = nil
      @admin_slow_call_threshold_ms = 10_000
      @admin_warning_thresholds = {
        runs: 1_000,
        error_rate: 0.1,
        total_tokens: 1_000_000,
        spend_microunits: 100_000_000,
        average_latency_ms: 10_000,
        slow_calls: 1,
        retries: 10,
        fallbacks: 10,
        tool_calls: 25,
        maximum_tool_calls_per_run: 5,
        expensive_model_runs: 1,
        destructive_requests: 1,
        confirmation_rejections: 1,
        batch_failures: 1,
        batch_expirations: 1,
        provider_error_rate: 0.2
      }
      @allowed_attachment_content_types = %w[
        image/png
        image/jpeg
        image/gif
        image/webp
        application/pdf
        application/json
        text/plain
        text/csv
        text/markdown
      ]
      @custom_tool_confirmation_handler = ->(**) { false }
      @custom_tool_timeout = 30
      @cost_catalogs = {}
      @execution_history_retention_period = nil
      @gemini_api_key = ENV.fetch("GEMINI_API_KEY", nil)
      @gemini_client = nil
      @maximum_attempts = 3
      @maximum_attachment_bytes = 20.megabytes
      @maximum_attachment_count = 10
      @maximum_attachment_total_bytes = 50.megabytes
      @maximum_custom_tool_rounds = 5
      @maximum_custom_tool_arguments_size = 64.kilobytes
      @maximum_custom_tool_result_size = 256.kilobytes
      @maximum_provider_fallbacks = 1
      @maximum_profile_fallbacks = 1
      @maximum_retries_per_candidate = 1
      @maximum_retained_response_size = 1.megabyte
      @maximum_decision_questions = Decisions::MAXIMUM_QUESTIONS
      @maximum_decision_state_characters = Decisions::MAXIMUM_STATE_CHARACTERS
      @maximum_decision_text_characters = Decisions::MAXIMUM_TEXT_CHARACTERS
      @maximum_decision_characters = Decisions::MAXIMUM_DECISION_CHARACTERS
      @instrumentation_enabled = true
      @notification_namespace = "recording_studio_ai"
      @openai_api_key = ENV.fetch("OPENAI_API_KEY", nil)
      @openai_client = nil
      @openai_webhook_secret = ENV.fetch("OPENAI_WEBHOOK_SECRET", nil)
      # Returns the initiator used when refresh_batch_from_webhook omits initiator:.
      # Example: ->(root_recording:, **) { SystemActor.instance }
      @webhook_batch_initiator = nil
      # Hosted chat walks each tier in order and uses the first hosted_agent
      # model. Luna is that default. On low it is also the first generation
      # candidate, so astra is listed after the Gemini hop. Medium and high
      # list luna again with the hosted entries. Astra stays available after it.
      # Luna's hosted reasoning effort defaults to medium on the model spec.
      # Astra sends no effort unless the entry sets reasoning_effort.
      @profiles = {
        low: [
          { provider: :openai, model: "gpt-6-luna" },
          { provider: :gemini, model: "gemini-3.5-flash-lite" },
          { provider: :openai, model: "gpt-6-astra" },
          { provider: :typesafe, model: "jev-latest" }
        ],
        medium: [
          { provider: :openai, model: "gpt-6.1-terra" },
          { provider: :gemini, model: "gemini-3.8-flash" },
          *hosted_chat_entries,
          { provider: :typesafe, model: "jev-latest" }
        ],
        high: [
          { provider: :openai, model: "gpt-6.2-sol" },
          { provider: :gemini, model: "gemini-3.1-pro-preview" },
          *hosted_chat_entries,
          { provider: :typesafe, model: "jev-latest" }
        ]
      }
      @profile_fallbacks = {}
      @model_fallbacks = {}
      @request_timeout = 120
      @retry_backoff_base = 0.25
      @retry_backoff_max = 5.0
      @retry_jitter = 0.2
      @retry_random = -> { rand }
      @retry_sleeper = ->(seconds) { sleep(seconds) }
      @response_sanitizer = nil
      @response_retention_period = 7.days
      @retain_responses = false
      @stream_idle_timeout = 30
      @total_execution_timeout = 300
      @typesafe_api_key = ENV.fetch("TYPESAFE_API_KEY", nil)
      @typesafe_client = nil
      @raise_on_missing_migrations = false
    end

    def validate!
      validate_integer!(:maximum_attempts, minimum: 1)
      %i[
        maximum_decision_questions maximum_decision_state_characters
        maximum_decision_text_characters maximum_decision_characters
      ].each { |name| validate_integer!(name, minimum: 1) }
      if maximum_decision_characters < maximum_decision_state_characters
        invalid_configuration!(
          "maximum_decision_characters must be at least maximum_decision_state_characters"
        )
      end
      if maximum_decision_characters < maximum_decision_text_characters
        invalid_configuration!(
          "maximum_decision_characters must be at least maximum_decision_text_characters"
        )
      end
      %i[
        maximum_attachment_count maximum_attachment_bytes maximum_attachment_total_bytes
        maximum_custom_tool_rounds maximum_custom_tool_arguments_size maximum_custom_tool_result_size maximum_provider_fallbacks
        maximum_profile_fallbacks maximum_retries_per_candidate maximum_retained_response_size
        admin_slow_call_threshold_ms
      ].each { |name| validate_integer!(name, minimum: 0) }
      %i[custom_tool_timeout request_timeout stream_idle_timeout total_execution_timeout retry_backoff_base
         retry_backoff_max].each { |name| validate_number!(name, minimum: 0) }
      validate_number!(:retry_jitter, minimum: 0, maximum: 1)
      if retry_backoff_max < retry_backoff_base
        invalid_configuration!("retry_backoff_max must be greater than or equal to retry_backoff_base")
      end
      invalid_configuration!("retry_random must respond to call") unless retry_random.respond_to?(:call)
      invalid_configuration!("retry_sleeper must respond to call") unless retry_sleeper.respond_to?(:call)
      if execution_history_retention_period &&
         (!execution_history_retention_period.respond_to?(:positive?) || !execution_history_retention_period.positive?)
        invalid_configuration!("execution_history_retention_period must be nil or a positive duration")
      end
      %i[batch_synchronization_interval response_retention_period].each do |name|
        value = public_send(name)
        invalid_configuration!("#{name} must be a positive duration") unless value.respond_to?(:positive?) && value.positive?
      end
      unless batch_synchronization_job.is_a?(String) || batch_synchronization_job.respond_to?(:perform_later)
        invalid_configuration!("batch_synchronization_job must respond to perform_later")
      end
      if !webhook_batch_initiator.nil? && !webhook_batch_initiator.respond_to?(:call)
        invalid_configuration!("webhook_batch_initiator must be nil or respond to call")
      end
      if !admin_runs_scope.nil? && !admin_runs_scope.respond_to?(:call)
        invalid_configuration!("admin_runs_scope must be nil or respond to call")
      end
      validate_credit_billing!
      normalize_profiles!
      normalize_model_fallbacks!
      validate_reasoning_efforts!
      self
    end

    def model_fallbacks_for(provider, model)
      Array(@model_fallbacks[[provider.to_sym, model.to_s]])
    end

    def batch_synchronization_job_class
      return batch_synchronization_job.constantize if batch_synchronization_job.is_a?(String)

      batch_synchronization_job
    end

    RECORDING_ID_FORMAT = /\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z/i

    # A loaded Recording, or +value+ when it is not a recording id.
    # Nil means that id was looked up and no recording exists.
    def resolved_root_recording(value)
      recording_class = studio_recording_class
      return value unless recording_class
      return value if value.is_a?(recording_class)

      id = recording_lookup_id(value)
      return value if id.nil?

      recording_class.find_by(id: id)
    end

    private

    def hosted_chat_entries
      [
        { provider: :openai, model: "gpt-6-luna" },
        { provider: :openai, model: "gpt-6-astra" }
      ]
    end

    def normalize_profiles!
      raw = @profiles || {}
      invalid_configuration!("profiles must be a Hash") unless raw.is_a?(Hash)

      @profiles = raw.each_with_object({}) do |(profile, entries), normalized|
        list = Array(entries)
        normalized[profile.to_sym] = list.each_with_index.map do |entry, index|
          normalize_profile_entry!(entry, path: "profiles[#{profile}][#{index}]")
        end
      end
    end

    def normalize_profile_entry!(entry, path)
      return entry if entry.is_a?(RecordingStudioAI::Candidate)

      as_configuration_error do
        normalized = RecordingStudioAI::FallbackEntries.symbolize_entry!(
          entry, path: path, extra_keys: [:capabilities]
        )
        built = {
          provider: RecordingStudioAI::FallbackEntries.require_value!(normalized[:provider], path: "#{path}.provider"),
          model: RecordingStudioAI::FallbackEntries.require_model!(normalized[:model], path: "#{path}.model")
        }
        if normalized.key?(:capabilities)
          built[:capabilities] = Array(normalized[:capabilities]).map(&:to_sym)
        end
        built.merge(RecordingStudioAI::FallbackEntries.optional_parameters!(normalized))
      end
    end

    def validate_reasoning_efforts!
      profiles.each do |profile, entries|
        Array(entries).each_with_index do |entry, index|
          check_reasoning_effort!(entry, "profiles[#{profile}][#{index}]")
        end
      end
      model_fallbacks.each do |(provider, model), entries|
        entries.each_with_index do |entry, index|
          check_reasoning_effort!(entry, "model_fallbacks[#{provider}/#{model}][#{index}]")
        end
      end
    end

    def check_reasoning_effort!(entry, path)
      return unless entry.is_a?(Hash) && entry[:reasoning_effort]

      provider = entry[:provider]
      model = entry[:model]
      spec = RecordingStudioAI.models.fetch(provider, model)&.parameter(:reasoning_effort)
      unless spec
        invalid_configuration!("#{path} reasoning_effort is not supported by #{provider}/#{model}")
      end

      allowed = Array(spec[:values]).map(&:to_s)
      return if allowed.include?(entry[:reasoning_effort].to_s)

      invalid_configuration!("#{path} reasoning_effort must be one of: #{allowed.join(', ')}")
    end

    def as_configuration_error
      yield
    rescue RecordingStudioAI::Errors::ContractValidationError => e
      invalid_configuration!(e.message)
    end

    def normalize_model_fallbacks!
      raw = @model_fallbacks || {}
      invalid_configuration!("model_fallbacks must be a Hash") unless raw.is_a?(Hash)

      normalized = {}
      raw.each do |key, entries|
        provider, model = normalize_model_fallback_key!(key)
        list = begin
          RecordingStudioAI::FallbackEntries.normalize_list!(entries, path: "model_fallbacks[#{provider}/#{model}]")
        rescue RecordingStudioAI::Errors::ContractValidationError => e
          invalid_configuration!(e.message)
        end
        normalized[[provider, model]] = list
      end
      @model_fallbacks = normalized
    end

    def normalize_model_fallback_key!(key)
      case key
      when Array
        invalid_configuration!("model_fallbacks keys must be [provider, model]") unless key.length == 2
        provider, model = key
      when String
        provider, model = key.split("/", 2)
        invalid_configuration!("model_fallbacks string keys must look like provider/model") if model.nil? || model.empty?
      else
        invalid_configuration!("model_fallbacks keys must be [provider, model] or \"provider/model\"")
      end

      provider = provider.to_sym
      model = model.to_s.strip
      invalid_configuration!("model_fallbacks provider is required") if provider.to_s.empty?
      invalid_configuration!("model_fallbacks model is required") if model.empty?
      [provider, model]
    end

    def install_shipped_providers
      [
        RecordingStudioAI::Providers::OpenAI,
        RecordingStudioAI::Providers::Gemini,
        RecordingStudioAI::Providers::TypeSafe
      ].each do |provider_class|
        store_provider(provider_class.provider_key, provider_class.new(configuration: self))
      end
    end

    def store_provider(key, provider)
      unless provider.is_a?(RecordingStudioAI::Providers::Base)
        raise RecordingStudioAI::Errors::ContractValidationError.new(
          "provider must inherit from RecordingStudioAI::Providers::Base",
          code: "configuration"
        )
      end

      @providers[key.to_sym] = provider
    end

    def validate_integer!(name, minimum:)
      value = public_send(name)
      return if value.is_a?(Integer) && value >= minimum

      invalid_configuration!("#{name} must be an Integer greater than or equal to #{minimum}")
    end

    def validate_number!(name, minimum:, maximum: nil)
      value = public_send(name)
      valid = value.is_a?(Numeric) && value.finite? && value >= minimum
      valid &&= value <= maximum if maximum
      return if valid

      range = maximum ? "between #{minimum} and #{maximum}" : "greater than or equal to #{minimum}"
      invalid_configuration!("#{name} must be a finite number #{range}")
    end

    def validate_credit_billing!
      if present_but_not_callable?(usage_handler)
        invalid_configuration!("usage_handler must respond to call")
      end
      if present_but_not_callable?(usage_precheck)
        invalid_configuration!("usage_precheck must respond to call")
      end
      validate_integer!(:minimum_credit_balance, minimum: 1)
      Credits.normalize_configuration!(self)
    end

    def present_but_not_callable?(value)
      !value.nil? && !value.respond_to?(:call)
    end

    def invalid_configuration!(message)
      raise RecordingStudioAI::Errors::ContractValidationError.new(message, code: "configuration")
    end

    def validate_recording_attribution!(root_recording:, context_recording:)
      root = resolved_root_recording(root_recording)
      unless studio_root?(root)
        raise ArgumentError, "root_recording must be a Recording Studio root"
      end
      return if context_recording.nil?

      unless context_recording.is_a?(studio_recording_class) &&
             context_recording.root_recording_id == root.id
        raise ArgumentError, "context_recording must belong to root_recording"
      end
    end

    def recording_lookup_id(value)
      return value if recording_id?(value)
      return unless carries_root_recording_id?(value)

      nested = value.root_recording_id
      nested if recording_id?(nested)
    end

    def recording_id?(value)
      value.is_a?(String) && RECORDING_ID_FORMAT.match?(value)
    end

    def carries_root_recording_id?(value)
      return false if value.is_a?(studio_recording_class)

      value.respond_to?(:root_recording_id)
    end

    def studio_root?(recording)
      recording_class = studio_recording_class
      recording_class && recording.is_a?(recording_class) &&
        recording.parent_recording_id.nil? &&
        recording.root_recording_id == recording.id
    end

    def studio_recording_class
      defined?(RecordingStudio::Recording) && RecordingStudio::Recording
    end
  end
end
