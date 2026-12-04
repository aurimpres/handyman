require "test_helper"

class AdminAccessTest < ActionDispatch::IntegrationTest
  setup do
    @admin = User.create!(email_address: "admin@example.com", password: "password123", admin: true)
    @user  = User.create!(email_address: "user@example.com",  password: "password123", admin: false)
  end

  test "anonymous visitor is redirected to login" do
    get admin_root_path
    assert_redirected_to new_session_path
  end

  test "non-admin user is redirected to root" do
    sign_in_as @user
    get admin_root_path
    assert_redirected_to root_path
  end

  test "admin reaches the dashboard" do
    sign_in_as @admin
    get admin_root_path
    assert_response :success
  end

  test "admin can grant admin to another user" do
    sign_in_as @admin
    patch admin_user_path(@user), params: { user: { admin: "1" } }
    assert @user.reload.admin?
  end

  test "admin cannot demote themselves" do
    sign_in_as @admin
    patch admin_user_path(@admin), params: { user: { admin: "0" } }
    assert @admin.reload.admin?, "admin should keep their own role"
  end

  test "admin cannot delete themselves" do
    sign_in_as @admin
    assert_no_difference -> { User.count } do
      delete admin_user_path(@admin)
    end
  end

  test "admin can delete another user" do
    sign_in_as @admin
    assert_difference -> { User.count }, -1 do
      delete admin_user_path(@user)
    end
  end

  test "admin can update settings" do
    sign_in_as @admin
    patch admin_settings_path, params: { dislike_threshold: 15 }
    assert_equal 15, Setting.dislike_threshold
  end

  test "admin can update a guide" do
    guide = Guide.create!(title: "Titlu vechi", slug: "admin-guide-#{SecureRandom.hex(3)}",
                          category: "altele", difficulty: "incepator", estimated_time: 10)
    sign_in_as @admin
    patch admin_guide_path(guide), params: { guide: { title: "Titlu nou" } }
    assert_equal "Titlu nou", guide.reload.title
  end

  test "admin can delete a guide" do
    guide = Guide.create!(title: "De șters", slug: "admin-guide-#{SecureRandom.hex(3)}",
                          category: "altele", difficulty: "incepator", estimated_time: 10)
    sign_in_as @admin
    assert_difference -> { Guide.count }, -1 do
      delete admin_guide_path(guide)
    end
  end

  test "admin can edit a guide step" do
    guide = guide_with_step
    step  = guide.steps.first
    sign_in_as @admin
    patch admin_guide_path(guide),
          params: { guide: { steps_attributes: { "0" => { id: step.id, position: 1,
                                                          title: "Titlu nou", instruction: "Fă ceva" } } } }
    assert_equal "Titlu nou", step.reload.title
  end

  test "admin can add a guide step" do
    guide = guide_with_step
    sign_in_as @admin
    assert_difference -> { guide.steps.count }, 1 do
      patch admin_guide_path(guide),
            params: { guide: { steps_attributes: { "1733345678" => { position: 2,
                                                                     title: "Pas nou", instruction: "Instrucțiune" } } } }
    end
  end

  test "admin can delete a guide step" do
    guide = guide_with_step
    step  = guide.steps.first
    sign_in_as @admin
    assert_difference -> { guide.steps.count }, -1 do
      patch admin_guide_path(guide),
            params: { guide: { steps_attributes: { "0" => { id: step.id, _destroy: "1" } } } }
    end
  end

  test "admin can attach an image to a guide" do
    guide = guide_with_step
    sign_in_as @admin
    patch admin_guide_path(guide),
          params: { guide: { image: fixture_file_upload("sample.png", "image/png") } }
    assert guide.reload.image.attached?
  end

  test "admin can attach an image to a guide step" do
    guide = guide_with_step
    step  = guide.steps.first
    sign_in_as @admin
    patch admin_guide_path(guide),
          params: { guide: { steps_attributes: { "0" => { id: step.id,
                                                          image: fixture_file_upload("sample.png", "image/png") } } } }
    assert step.reload.image.attached?
  end

  private

  def guide_with_step
    guide = Guide.create!(title: "Ghid cu pași", slug: "admin-steps-#{SecureRandom.hex(3)}",
                          category: "altele", difficulty: "incepator", estimated_time: 10)
    guide.steps.create!(position: 1, title: "Pas vechi", instruction: "Fă ceva")
    guide
  end
end
