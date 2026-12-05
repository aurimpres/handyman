# Attaches pre-generated sketch images (tmp/sketches/<slug>.<ext>, produced by
# `rake sketches:generate`) to their matching guides as `guide.image`.
class SketchImporter
  EXTENSIONS = %w[jpg jpeg png webp].freeze
  CONTENT_TYPES = {
    "jpg" => "image/jpeg", "jpeg" => "image/jpeg",
    "png" => "image/png",  "webp" => "image/webp"
  }.freeze

  def self.call(dir:, force: false)
    new(dir, force:).call
  end

  def initialize(dir, force: false)
    @dir   = dir.to_s
    @force = force
  end

  # Returns a tally: { attached:, skipped:, missing: }.
  def call
    result = { attached: 0, skipped: 0, missing: 0 }

    Guide.find_each do |guide|
      file = file_for(guide.slug)
      if file.nil?
        result[:missing] += 1
      elsif guide.image.attached? && !@force
        result[:skipped] += 1
      else
        attach(guide, file)
        result[:attached] += 1
      end
    end

    result
  end

  private

  def file_for(slug)
    EXTENSIONS
      .map { |ext| File.join(@dir, "#{slug}.#{ext}") }
      .find { |path| File.file?(path) }
  end

  def attach(guide, file)
    ext = File.extname(file).delete(".").downcase
    File.open(file) do |io|
      guide.image.attach(
        io: io,
        filename: File.basename(file),
        content_type: CONTENT_TYPES[ext] || "image/jpeg"
      )
    end
  end
end
