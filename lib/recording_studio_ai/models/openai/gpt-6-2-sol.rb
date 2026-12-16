# frozen_string_literal: true

require_relative "constants"

# Standard price per 1M tokens: $2 input, $10 output.
# Above 272K input tokens, input and cache rates double and output is 1.5x.
# Context window 1,050,000. Max output 128,000.
# Inputs: text, image, and PDF. Structured output, streaming, and batch.
# reasoning.effort: low, medium, high, xhigh, max. The API rejects none.
# No published default, so an omitted effort is not sent.
RecordingStudioAI.models.register(
  provider: :openai,
  key: "gpt-6-2-sol",
  model: "gpt-6.2-sol",
  display_name: "GPT-6.2 Sol",
  operations: [:generation],
  delivery: RecordingStudioAI::Models::Openai::Constants::DELIVERY,
  parameters: {
    temperature: RecordingStudioAI::Models::Openai::Constants::TEMPERATURE,
    verbosity: RecordingStudioAI::Models::Openai::Constants.verbosity(default: "medium"),
    max_output_tokens: RecordingStudioAI::Models::Openai::Constants.max_output_tokens(default: 16_384),
    reasoning_effort: RecordingStudioAI::Models::Openai::Constants.reasoning_effort(
      values: %w[low medium high xhigh max]
    )
  },
  tools: RecordingStudioAI::Models::Openai::Constants::FULL_TOOLS,
  modalities: RecordingStudioAI::Models::Openai::Constants::MODALITIES
)
