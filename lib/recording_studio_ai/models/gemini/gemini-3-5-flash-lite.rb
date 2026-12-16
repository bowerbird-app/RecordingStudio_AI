# frozen_string_literal: true

require_relative "constants"

# Standard price per 1M tokens: $0.30 input, $2.50 output.
# Context window 1,048,576. Max output 65,536.
# Inputs: text, image, audio, video, and PDF. Structured output, streaming, and batch.
RecordingStudioAI.models.register(
  provider: :gemini,
  key: "gemini-3-5-flash-lite",
  model: "gemini-3.5-flash-lite",
  display_name: "Gemini 3.5 Flash-Lite",
  operations: [:generation],
  delivery: RecordingStudioAI::Models::Gemini::Constants::DELIVERY,
  parameters: {
    temperature: RecordingStudioAI::Models::Gemini::Constants::TEMPERATURE,
    max_output_tokens: RecordingStudioAI::Models::Gemini::Constants.max_output_tokens(default: 4_096)
  },
  tools: RecordingStudioAI::Models::Gemini::Constants::TOOLS,
  modalities: RecordingStudioAI::Models::Gemini::Constants::MODALITIES
)
