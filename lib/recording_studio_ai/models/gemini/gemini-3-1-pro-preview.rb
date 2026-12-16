# frozen_string_literal: true

require_relative "constants"

# Still available. No shutdown date announced.
# Standard price per 1M tokens: $2 input, $12 output for prompts up to 200k tokens.
# Prompts above 200k tokens are $4 input and $18 output.
# Context window 1,048,576. Max output 65,536.
# Inputs: text, image, audio, video, and PDF. Structured output, streaming, and batch.
RecordingStudioAI.models.register(
  provider: :gemini,
  key: "gemini-3-1-pro-preview",
  model: "gemini-3.1-pro-preview",
  display_name: "Gemini 3.1 Pro Preview",
  operations: [:generation],
  delivery: RecordingStudioAI::Models::Gemini::Constants::DELIVERY,
  parameters: {
    temperature: RecordingStudioAI::Models::Gemini::Constants::TEMPERATURE,
    max_output_tokens: RecordingStudioAI::Models::Gemini::Constants.max_output_tokens(default: 8_192)
  },
  tools: RecordingStudioAI::Models::Gemini::Constants::TOOLS,
  modalities: RecordingStudioAI::Models::Gemini::Constants::MODALITIES
)
