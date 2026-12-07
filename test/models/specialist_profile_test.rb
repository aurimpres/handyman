require "test_helper"

class SpecialistProfileTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(email_address: "spec@example.com", password: "password123")
  end

  test "generates an ASCII slug from the display name (diacritics folded)" do
    profile = SpecialistProfile.create!(user: @user, display_name: "Electricianul Ștefan Țîrcă")
    assert_equal "electricianul-stefan-tirca", profile.slug
  end

  test "slug collisions get a numeric suffix" do
    SpecialistProfile.create!(user: @user, display_name: "Instalator Pro")
    other = User.create!(email_address: "spec2@example.com", password: "password123")
    dup = SpecialistProfile.create!(user: other, display_name: "Instalator Pro")
    assert_equal "instalator-pro-2", dup.slug
  end

  test "defaults to pending and is not public until approved" do
    profile = SpecialistProfile.create!(user: @user, display_name: "Test")
    assert profile.pending?
    assert_not profile.public?

    admin = User.create!(email_address: "a@example.com", password: "password123", admin: true)
    profile.approve!(admin)
    assert profile.approved?
    assert profile.public?
    assert_equal admin, profile.approved_by
    assert profile.approved_at.present?
  end

  test "rejects a malformed website and a bad category" do
    assert_not SpecialistProfile.new(user: @user, display_name: "X", website: "nope").valid?
    assert_not SpecialistProfile.new(user: @user, display_name: "X", category: "banana").valid?
    assert SpecialistProfile.new(user: @user, display_name: "X", website: "https://ok.ro", category: "electric").valid?
  end

  test "credential_type must be a known value (or blank)" do
    assert_not SpecialistProfile.new(user: @user, display_name: "X", credential_type: "BOGUS").valid?
    assert SpecialistProfile.new(user: @user, display_name: "X", credential_type: "ANRE").valid?
    assert SpecialistProfile.new(user: @user, display_name: "X", credential_type: "").valid?
  end

  test "one profile per user" do
    SpecialistProfile.create!(user: @user, display_name: "One")
    assert_not SpecialistProfile.new(user: @user, display_name: "Two").valid?
  end

  # ── Credential upload validation ──
  test "accepts image and pdf credentials" do
    profile = SpecialistProfile.new(user: @user, display_name: "X")
    attach_credential(profile, content_type: "image/png", filename: "a.png")
    attach_credential(profile, content_type: "application/pdf", filename: "b.pdf")
    assert profile.valid?, profile.errors.full_messages.to_sentence
  end

  test "rejects a credential with a disallowed content type" do
    profile = SpecialistProfile.new(user: @user, display_name: "X")
    attach_credential(profile, content_type: "text/html", filename: "evil.html")
    assert_not profile.valid?
    assert profile.errors[:credentials].any?
  end

  test "rejects more than the credential limit" do
    profile = SpecialistProfile.new(user: @user, display_name: "X")
    (SpecialistProfile::MAX_CREDENTIALS + 1).times { |i| attach_credential(profile, filename: "d#{i}.png") }
    assert_not profile.valid?
    assert profile.errors[:credentials].any?
  end

  private

  # identify: false keeps the declared content_type (Active Storage would otherwise
  # re-detect it from the PNG bytes), so we can exercise the validation directly.
  def attach_credential(profile, content_type: "image/png", filename: "doc.png")
    profile.credentials.attach(
      io: File.open(Rails.root.join("test/fixtures/files/sample.png")),
      filename: filename, content_type: content_type, identify: false
    )
  end
end
