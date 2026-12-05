require "test_helper"

class SketchImporterTest < ActiveSupport::TestCase
  setup do
    @dir   = Dir.mktmpdir
    @guide = Guide.create!(title: "Bec", slug: "bec-sketch-#{SecureRandom.hex(3)}",
                           category: "electric", difficulty: "incepator", estimated_time: 5)
  end

  teardown { FileUtils.remove_entry(@dir) }

  def write_sketch(slug, ext: "png")
    FileUtils.cp(file_fixture("sample.png"), File.join(@dir, "#{slug}.#{ext}"))
  end

  test "attaches a matching sketch to the guide" do
    write_sketch(@guide.slug)
    result = SketchImporter.call(dir: @dir)

    assert @guide.reload.image.attached?
    assert_equal 1, result[:attached]
  end

  test "skips a guide that already has an image unless forced" do
    write_sketch(@guide.slug)
    @guide.image.attach(io: File.open(file_fixture("sample.png")), filename: "existing.png",
                        content_type: "image/png")

    result = SketchImporter.call(dir: @dir)
    assert_equal 1, result[:skipped]
    assert_equal 0, result[:attached]

    forced = SketchImporter.call(dir: @dir, force: true)
    assert_equal 1, forced[:attached]
  end

  test "counts a guide with no matching file as missing" do
    result = SketchImporter.call(dir: @dir)
    assert_equal 1, result[:missing]
    assert_not @guide.reload.image.attached?
  end
end
