require "test_helper"

class JobRequestsTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    @original_adapter = ActiveJob::Base.queue_adapter
    ActiveJob::Base.queue_adapter = :test
    # Make the composer use its (no-network) fallback instead of calling Gemini.
    @google_key = ENV.delete("GOOGLE_API_KEY")
    @client    = User.create!(email_address: "client@ex.com", password: "password123", email_verified_at: Time.current)
    @spec_user = User.create!(email_address: "spec@ex.com", password: "password123")
    @specialist = SpecialistProfile.create!(user: @spec_user, display_name: "Electric Pro",
                                            status: :approved, category: "electric", accepts_leads: true)
  end
  teardown do
    ActiveJob::Base.queue_adapter = @original_adapter
    ENV["GOOGLE_API_KEY"] = @google_key if @google_key
  end

  test "sending the fișă requires login" do
    get new_specialist_job_request_path(@specialist)
    assert_redirected_to new_session_path
  end

  test "a logged-in client sends a fișă; specialist + client emails are enqueued" do
    sign_in_as @client
    assert_difference -> { JobRequest.count } => 1 do
      assert_enqueued_emails 2 do # to_specialist + client confirmation
        post specialist_job_request_path(@specialist), params: { job_request: {
          problem_text: "Priza din bucătărie nu are curent", contact_phone: "0700111222", contact_email: "client@ex.com"
        } }
      end
    end
    jr = JobRequest.last
    assert_equal @specialist, jr.specialist_profile
    assert_equal @client, jr.user
    assert jr.fisa.present?, "fișa should be composed"
    assert_redirected_to specialist_path(@specialist)
  end

  test "phone is required" do
    sign_in_as @client
    assert_no_difference -> { JobRequest.count } do
      post specialist_job_request_path(@specialist), params: { job_request: { problem_text: "o problemă aici" } }
    end
    assert_response :unprocessable_entity
  end

  test "cannot send to a specialist not accepting leads" do
    @specialist.update!(accepts_leads: false)
    sign_in_as @client
    assert_no_difference -> { JobRequest.count } do
      post specialist_job_request_path(@specialist), params: { job_request: { problem_text: "problema mea", contact_phone: "0700111222" } }
    end
    assert_redirected_to specialist_path(@specialist)
  end

  test "specialist sees their inbox; a non-specialist is redirected" do
    JobRequest.create!(specialist_profile: @specialist, user: @client, problem_text: "test problema",
                       contact_phone: "0700111222", fisa: { "titlu_scurt" => "Priză defectă" })
    sign_in_as @spec_user
    get specialist_leads_path
    assert_response :success
    assert_match "Priză defectă", response.body

    sign_in_as @client
    get specialist_leads_path
    assert_redirected_to root_path
  end

  test "admin lists job requests" do
    admin = User.create!(email_address: "adm@ex.com", password: "password123", admin: true)
    JobRequest.create!(specialist_profile: @specialist, user: @client, problem_text: "test problema",
                       contact_phone: "0700111222", fisa: {})
    sign_in_as admin
    get admin_job_requests_path
    assert_response :success
  end

  test "specialist updates a lead's status and it stamps status_updated_at" do
    jr = JobRequest.create!(specialist_profile: @specialist, user: @client,
                            problem_text: "test problema", contact_phone: "0700111222", fisa: {})
    sign_in_as @spec_user
    patch specialist_lead_path(jr), params: { status: "accepted" }
    assert_redirected_to specialist_leads_path
    assert_equal "accepted", jr.reload.status
    assert jr.status_updated_at.present?
  end

  test "specialist cannot update another specialist's lead" do
    other_user = User.create!(email_address: "other-spec@ex.com", password: "password123")
    other_spec = SpecialistProfile.create!(user: other_user, display_name: "Alt Pro",
                                           status: :approved, category: "electric", accepts_leads: true)
    jr = JobRequest.create!(specialist_profile: other_spec, user: @client,
                            problem_text: "test problema", contact_phone: "0700111222", fisa: {})
    sign_in_as @spec_user
    patch specialist_lead_path(jr), params: { status: "accepted" }
    assert_response :not_found
    assert_equal "sent", jr.reload.status
  end

  test "an invalid status is rejected" do
    jr = JobRequest.create!(specialist_profile: @specialist, user: @client,
                            problem_text: "test problema", contact_phone: "0700111222", fisa: {})
    sign_in_as @spec_user
    patch specialist_lead_path(jr), params: { status: "sent" }
    assert_equal "sent", jr.reload.status
    assert_equal "Status invalid.", flash[:alert]
  end

  test "client sees their own requests with status at cererile-mele" do
    JobRequest.create!(specialist_profile: @specialist, user: @client, problem_text: "test problema",
                       contact_phone: "0700111222", status: "accepted", fisa: { "titlu_scurt" => "Priză defectă" })
    sign_in_as @client
    get client_requests_path
    assert_response :success
    assert_match "Priză defectă", response.body
    assert_match "Acceptată", response.body
  end

  test "cererile-mele requires login" do
    get client_requests_path
    assert_redirected_to new_session_path
  end
end
