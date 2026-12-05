require "test_helper"

class PurgeExpiredSessionPhotosJobTest < ActiveSupport::TestCase
  setup do
    @guide   = Guide.create!(title: "G", slug: "g-#{SecureRandom.hex(3)}",
                             category: "altele", difficulty: "incepator", estimated_time: 5)
    @session = @guide.repair_sessions.create!(status: :active, current_step_position: 1, confirmed_gates: [])
  end

  def make_photo
    photo = @session.session_photos.build
    photo.image.attach(io: File.open(file_fixture("sample.png")), filename: "s.png", content_type: "image/png")
    photo.save!
    photo
  end

  test "purges expired photos and keeps fresh ones" do
    expired = make_photo
    expired.update_column(:purge_at, 1.day.ago)
    fresh = make_photo # purge_at defaults to 7 days out

    assert_difference -> { SessionPhoto.count }, -1 do
      PurgeExpiredSessionPhotosJob.perform_now
    end
    assert_not SessionPhoto.exists?(expired.id)
    assert SessionPhoto.exists?(fresh.id)
  end
end
