# Shared content-type + size validation for an attached image. Validates only
# when something is attached, so it works for both required and optional images.
module ValidatableImage
  extend ActiveSupport::Concern

  CONTENT_TYPES  = %w[image/png image/jpeg image/jpg image/webp].freeze
  DOCUMENT_TYPES = (CONTENT_TYPES + %w[application/pdf]).freeze
  MAX_BYTES = 10.megabytes

  class_methods do
    def validates_image(attr, max: MAX_BYTES, allowed: CONTENT_TYPES)
      validate do
        attachment = public_send(attr)
        next unless attachment.attached?

        unless attachment.content_type.in?(allowed)
          errors.add(attr, "trebuie să fie o imagine (JPG, PNG sau WebP)")
        end
        if attachment.byte_size > max
          errors.add(attr, "este prea mare (max #{max / 1.megabyte} MB)")
        end
      end
    end

    # Same checks for a has_many_attached collection, with a count cap. Allows
    # PDFs by default (e.g. authorisation documents).
    def validates_attachments(attr, max: MAX_BYTES, allowed: DOCUMENT_TYPES, limit:)
      validate do
        collection = public_send(attr)
        next unless collection.attached?

        errors.add(attr, "cel mult #{limit} fișiere") if collection.count > limit
        collection.each do |doc|
          errors.add(attr, "tip neacceptat: #{doc.filename}") unless doc.content_type.in?(allowed)
          errors.add(attr, "prea mare: #{doc.filename} (max #{max / 1.megabyte} MB)") if doc.byte_size > max
        end
      end
    end
  end
end
