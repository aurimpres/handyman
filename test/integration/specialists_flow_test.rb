require "test_helper"

class SpecialistsFlowTest < ActionDispatch::IntegrationTest
  setup do
    @user  = User.create!(email_address: "appl@example.com", password: "password123", email_verified_at: Time.current)
    @admin = User.create!(email_address: "adm2@example.com", password: "password123", admin: true)
    @guide = Guide.create!(title: "Montaj test", slug: "mt-#{SecureRandom.hex(3)}",
                           category: "electric", difficulty: "incepator", estimated_time: 15, description: "x")
    @guide.steps.create!(position: 1, title: "Pas", instruction: "Fă ceva.")
  end

  def approved_specialist(email: "s#{SecureRandom.hex(2)}@example.com", **attrs)
    u = User.create!(email_address: email, password: "password123", email_verified_at: Time.current)
    SpecialistProfile.create!({ user: u, display_name: "Spec #{SecureRandom.hex(2)}", status: :approved }.merge(attrs))
  end

  # ── Self-service application (logged-in user submits their own profile) ──
  test "a logged-in user submits a specialist application as pending" do
    sign_in_as @user
    assert_difference -> { SpecialistProfile.count } => 1 do
      post specialist_application_path, params: { specialist_profile: {
        display_name: "Electricianul Meu", category: "electric", credential_type: "ANRE", phone: "0700333444"
      } }
    end
    profile = @user.reload.specialist_profile
    assert profile.pending?, "a self-submitted application must start as pending"
    assert_equal "ANRE", profile.credential_type
    assert_redirected_to specialist_application_path
  end

  test "self-service cannot set status or featured" do
    sign_in_as @user
    post specialist_application_path, params: { specialist_profile: {
      display_name: "Sneaky", status: "approved", featured: "1"
    } }
    profile = @user.reload.specialist_profile
    assert profile.pending?, "status must be ignored from the public form"
    assert_not profile.featured?, "featured must be ignored from the public form"
  end

  test "a user edits their own pending application without changing status" do
    sign_in_as @user
    @user.create_specialist_profile!(display_name: "Old", status: :pending)
    patch specialist_application_path, params: { specialist_profile: { display_name: "New" } }
    assert_equal "New", @user.reload.specialist_profile.display_name
    assert @user.specialist_profile.pending?
  end

  test "application routes require authentication" do
    get new_specialist_application_path
    assert_redirected_to new_session_path
  end

  # ── Admin creates the profile for a registered user (fallback path) ──
  test "admin creates a specialist for a registered user" do
    sign_in_as @admin
    assert_difference -> { SpecialistProfile.count } => 1 do
      post admin_specialists_path, params: { specialist_profile: {
        user_id: @user.id, display_name: "Instalatorul Meu", category: "instalatii",
        phone: "0700111222", status: "approved"
      } }
    end
    profile = @user.reload.specialist_profile
    assert profile.approved?
    assert_equal @admin, profile.approved_by
    assert_redirected_to admin_specialist_path(profile)
  end

  test "admin create fails without a user" do
    sign_in_as @admin
    assert_no_difference -> { SpecialistProfile.count } do
      post admin_specialists_path, params: { specialist_profile: { display_name: "No user" } }
    end
    assert_response :unprocessable_entity
  end

  test "admin edits a specialist profile" do
    profile = SpecialistProfile.create!(user: @user, display_name: "Old")
    sign_in_as @admin
    patch admin_specialist_path(profile), params: { specialist_profile: { display_name: "New Name" } }
    assert_equal "New Name", profile.reload.display_name
  end

  # ── Admin approval ──
  test "non-admin cannot reach specialists admin" do
    sign_in_as @user
    get admin_specialists_path
    assert_redirected_to root_path
  end

  test "admin approves a specialist" do
    profile = SpecialistProfile.create!(user: @user, display_name: "X")
    sign_in_as @admin
    patch approve_admin_specialist_path(profile)
    assert_redirected_to admin_specialist_path(profile)
    assert profile.reload.approved?
    assert_equal @admin, profile.approved_by
  end

  # ── Public profile visibility ──
  test "approved profile is public, pending is 404" do
    approved = approved_specialist
    get specialist_path(approved)
    assert_response :success

    pending = SpecialistProfile.create!(user: @user, display_name: "Pending One")
    get specialist_path(pending)
    assert_response :not_found
  end

  # ── Guide approval flow ──
  test "approved specialist marks a guide; it is hidden until admin confirms" do
    profile = approved_specialist
    sign_in_as profile.user

    assert_difference -> { GuideApproval.count } => 1 do
      post guide_approvals_path, params: { guide_slug: @guide.slug }
    end
    assert_redirected_to guide_path(@guide)

    # Not public yet.
    get guide_path(@guide)
    assert_no_match "Cheamă un specialist acum", response.body

    # Admin confirms → now public.
    GuideApproval.last.confirm!(@admin)
    get guide_path(@guide)
    assert_match "Cheamă un specialist acum", response.body
    assert_match "Revizuit de specialist", response.body
  end

  test "non-specialist cannot mark a guide" do
    sign_in_as @user # verified but not a specialist
    assert_no_difference -> { GuideApproval.count } do
      post guide_approvals_path, params: { guide_slug: @guide.slug }
    end
    assert_redirected_to root_path
  end

  # ── Call tracking (monetization) ──
  test "contact endpoint tracks clicks and returns the phone when public" do
    profile = approved_specialist(phone: "0712000000", phone_public: true)
    assert_difference -> { profile.reload.call_clicks_count } => 1 do
      post contact_specialist_path(profile)
    end
    assert_response :success
    assert_equal "0712000000", response.parsed_body["phone"]
  end

  test "contact tracks the click but hides the number when phone is private" do
    profile = approved_specialist(phone: "0712000000", phone_public: false)
    post contact_specialist_path(profile)
    assert_response :no_content
    assert_equal 1, profile.reload.call_clicks_count
  end
end
