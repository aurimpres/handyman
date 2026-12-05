require "test_helper"

class GuideApprovalTest < ActiveSupport::TestCase
  setup do
    @guide = Guide.create!(title: "Ghid", slug: "g-#{SecureRandom.hex(3)}",
                           category: "electric", difficulty: "incepator", estimated_time: 10)
    @user  = User.create!(email_address: "s@example.com", password: "password123")
    @profile = SpecialistProfile.create!(user: @user, display_name: "Spec", status: :approved)
    @admin = User.create!(email_address: "adm@example.com", password: "password123", admin: true)
  end

  test "a specialist can approve a guide only once" do
    GuideApproval.create!(guide: @guide, specialist_profile: @profile)
    dup = GuideApproval.new(guide: @guide, specialist_profile: @profile)
    assert_not dup.valid?
  end

  test "confirm! and unconfirm! toggle admin confirmation" do
    approval = GuideApproval.create!(guide: @guide, specialist_profile: @profile)
    assert_not approval.confirmed_by_admin?
    assert_empty GuideApproval.confirmed

    approval.confirm!(@admin)
    assert approval.confirmed_by_admin?
    assert_equal @admin, approval.confirmed_by
    assert_includes GuideApproval.confirmed, approval

    approval.unconfirm!
    assert_not approval.confirmed_by_admin?
  end

  test "guide surfaces only admin-confirmed approvals from approved specialists" do
    approval = GuideApproval.create!(guide: @guide, specialist_profile: @profile)
    assert_not @guide.reviewed_by_specialist?

    approval.confirm!(@admin)
    assert @guide.reviewed_by_specialist?
    assert_includes @guide.confirmed_specialists, @profile

    # A confirmed approval from a non-approved specialist is not surfaced.
    @profile.update!(status: :suspended)
    assert_not @guide.reviewed_by_specialist?
  end
end
