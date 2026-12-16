# frozen_string_literal: true

require "test_helper"

class ModelRefreshTest < Minitest::Test
  ProviderFailure = Struct.new(:status, :code, :message, :provider_message, :body, keyword_init: true)

  def test_shut_down_model_error_is_fallback_eligible_and_other_invalid_requests_are_not
    missing = normalize_provider_error(
      status: 404,
      code: "model_not_found",
      message: "The model `gpt-5` does not exist"
    )
    shut_down = normalize_provider_error(
      status: 400,
      message: "The model gpt-5 was shut down."
    )
    gemini = normalize_provider_error(
      status: 404,
      code: "NOT_FOUND",
      message: "Gemini request failed",
      provider_message: "models/gemini-2.5-pro is not found for API version v1beta, " \
                        "or is not supported for generateContent."
    )
    body_only = normalize_provider_error(
      status: 404,
      message: "Gemini request failed",
      body: { "error" => { "message" => "models/gemini-2.5-flash is not found", "code" => 404 } }
    )
    batch = normalize_provider_error(status: 404, message: "No batch found")
    schema = normalize_provider_error(status: 400, message: "Invalid schema")

    [missing, shut_down, gemini, body_only].each do |error|
      assert_equal "unsupported_model", error.category
      assert_equal "Provider model is not available.", error.message
      refute error.retryable?
      assert error.fallback_eligible?
    end

    [batch, schema].each do |error|
      assert_equal "invalid_request", error.category
      assert_equal "Provider rejected the request.", error.message
      refute error.retryable?
      refute error.fallback_eligible?
    end
  end

  def test_attachment_detail_is_optional_and_validated
    configuration = RecordingStudioAI::Configuration.new
    image = png_attachment
    plain = RecordingStudioAI::Attachments.validate!([image], configuration: configuration).first
    detailed = RecordingStudioAI::Attachments.validate!(
      [image.merge(detail: :high)],
      configuration: configuration
    ).first

    refute plain.key?(:detail)
    assert_equal "high", detailed[:detail]

    error = assert_raises(RecordingStudioAI::Errors::ContractValidationError) do
      RecordingStudioAI::Attachments.validate!(
        [image.merge(detail: "medium")],
        configuration: configuration
      )
    end
    assert_equal "attachment_validation", error.code
    assert_match(/attachments\[0\].detail must be low, high, original, or auto/, error.message)
  end

  def test_openai_maps_detail_and_sends_high_for_original_files
    provider = RecordingStudioAI::Providers::OpenAI.new(configuration: RecordingStudioAI::Configuration.new)
    image = png_attachment
    pdf = pdf_attachment

    omitted = provider.send(:attachment_parts, { attachments: [image] })
    original_image = provider.send(:attachment_parts, { attachments: [image.merge(detail: "original")] })
    original_pdf = provider.send(:attachment_parts, { attachments: [pdf.merge(detail: "original")] })
    auto_pdf = provider.send(:attachment_parts, { attachments: [pdf.merge(detail: "auto")] })

    refute omitted.first.key?(:detail)
    assert_equal "input_image", original_image.first[:type]
    assert_equal "original", original_image.first[:detail]
    assert_equal "input_file", original_pdf.first[:type]
    assert_equal "high", original_pdf.first[:detail]
    assert_equal "auto", auto_pdf.first[:detail]
  end

  def test_gemini_maps_detail_to_media_resolution_and_omits_auto
    provider = RecordingStudioAI::Providers::Gemini.new(configuration: RecordingStudioAI::Configuration.new)
    image = png_attachment
    encoded = Base64.strict_encode64(image[:data])

    omitted = provider.send(:attachment_parts, { attachments: [image] })
    original = provider.send(:attachment_parts, { attachments: [image.merge(detail: "original")] })
    auto = provider.send(:attachment_parts, { attachments: [image.merge(detail: "auto")] })

    assert_equal [{ inline_data: { mime_type: "image/png", data: encoded } }], omitted
    assert_equal(
      {
        inline_data: { mime_type: "image/png", data: encoded },
        media_resolution: { level: "MEDIA_RESOLUTION_ULTRA_HIGH" }
      },
      original.first
    )
    assert_equal "MEDIA_RESOLUTION_LOW", provider.send(
      :attachment_parts, { attachments: [image.merge(detail: "low")] }
    ).first.dig(:media_resolution, :level)
    assert_equal "MEDIA_RESOLUTION_HIGH", provider.send(
      :attachment_parts, { attachments: [image.merge(detail: "high")] }
    ).first.dig(:media_resolution, :level)
    refute auto.first.key?(:media_resolution)

    client = RecordingStudioAI::ProviderClients::Gemini.new(api_key: "test-key", timeout: 1)
    wire = client.send(:normalize_part, original.first)
    assert_equal(
      {
        inlineData: { mimeType: "image/png", data: encoded },
        mediaResolution: { level: "MEDIA_RESOLUTION_ULTRA_HIGH" }
      },
      wire
    )
  end

  private

  def normalize_provider_error(**attributes)
    RecordingStudioAI::Providers::ProviderError.normalize(
      ProviderFailure.new(**attributes),
      provider: :openai
    )
  end

  def png_attachment
    {
      type: :image,
      content_type: "image/png",
      data: "\x89PNG\r\n\x1A\nimage".b,
      filename: "picture.png"
    }
  end

  def pdf_attachment
    {
      type: :file,
      content_type: "application/pdf",
      data: "%PDF-1.4\n".b,
      filename: "notes.pdf"
    }
  end
end
