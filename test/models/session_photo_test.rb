require "test_helper"

class SessionPhotoTest < ActiveSupport::TestCase
  setup do
    @guide   = Guide.create!(title: "G", slug: "g-#{SecureRandom.hex(3)}",
                             category: "altele", difficulty: "incepator", estimated_time: 5)
    @session = @guide.repair_sessions.create!(status: :active, current_step_position: 1, confirmed_gates: [])
  end

  def photo_with(io:, filename:, content_type:)
    photo = @session.session_photos.build
    photo.image.attach(io: io, filename: filename, content_type: content_type)
    photo
  end

  test "accepts a valid image" do
    photo = photo_with(io: File.open(file_fixture("sample.png")), filename: "s.png", content_type: "image/png")
    assert photo.valid?
  end

  test "rejects a non-image upload" do
    photo = photo_with(io: StringIO.new("nope"), filename: "x.txt", content_type: "text/plain")
    assert_not photo.valid?
    assert photo.errors[:image].any?
  end

  test "expired scope selects photos past purge_at" do
    photo = photo_with(io: File.open(file_fixture("sample.png")), filename: "s.png", content_type: "image/png")
    photo.save!
    assert_not_includes SessionPhoto.expired, photo # purge_at is 7 days out

    photo.update_column(:purge_at, 1.day.ago)
    assert_includes SessionPhoto.expired, photo
  end
end
