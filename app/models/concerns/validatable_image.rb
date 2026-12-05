# Shared content-type + size validation for an attached image. Validates only
# when something is attached, so it works for both required and optional images.
module ValidatableImage
  extend ActiveSupport::Concern

  CONTENT_TYPES = %w[image/png image/jpeg image/jpg image/webp].freeze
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
  end
end
