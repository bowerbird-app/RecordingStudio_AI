# frozen_string_literal: true

require_relative "constants"

# Standard price per 1M tokens through 31 Dec 2026: $0.75 input, $3.75 output.
# Rises to $1.50 input and $7.50 output on 1 Jan 2027.
# Context window 1,048,576. Max output 65,536.
# Inputs: text, image, audio, video, and PDF. Structured output, streaming, and batch.
RecordingStudioAI.models.register(
  provider: :gemini,
  key: "gemini-3-8-flash",
  model: "gemini-3.8-flash",
  display_name: "Gemini 3.8 Flash",
  operations: [:generation],
  delivery: RecordingStudioAI::Models::Gemini::Constants::DELIVERY,
  parameters: {
    temperature: RecordingStudioAI::Models::Gemini::Constants::TEMPERATURE,
    max_output_tokens: RecordingStudioAI::Models::Gemini::Constants.max_output_tokens(default: 8_192)
  },
  tools: RecordingStudioAI::Models::Gemini::Constants::TOOLS,
  modalities: RecordingStudioAI::Models::Gemini::Constants::MODALITIES
)
