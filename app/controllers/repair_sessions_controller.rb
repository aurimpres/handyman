class RepairSessionsController < ApplicationController
  rate_limit to: 20, within: 1.minute, only: :ask_ai,
             with: -> { redirect_back fallback_location: root_path, alert: "Prea multe întrebări. Așteaptă un moment." }

  before_action :set_guide, only: %i[new create]
  before_action :block_informational_guide, only: %i[new create]
  before_action :set_session, only: %i[show update destroy advance_step retreat_step confirm_gate ask_ai upload_photo save]
  before_action :check_photo_credit, only: %i[upload_photo]

  def new
  end

  def create
    @session = @guide.repair_sessions.build(
      status: :active,
      current_step_position: 1,
      confirmed_gates: []
    )
    if @session.save
      remember_repair_session(@session)
      redirect_to @session
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @step = @session.current_step
    @guide = @session.guide
    @user_review = current_user && @guide.reviews.find_by(user: current_user) if @session.completed?
  end

  def update
    head :no_content
  end

  def destroy
    @session.stop!
    redirect_to guide_path(@session.guide), notice: "Sesiunea a fost oprită."
  end

  def advance_step
    if @session.active?
      @session.advance!
      flash[:notice] = "Pas finalizat." if @session.reload.completed?
    end
    redirect_to @session
  end

  def retreat_step
    @session.retreat! if @session.active?
    redirect_to @session
  end

  def confirm_gate
    step = @session.current_step
    @session.confirm_gate!(step) if step&.safety_gate? && @session.active?
    redirect_to @session
  end

  def ask_ai
    if AiBudget.exceeded?
      return redirect_to @session, alert: "Serviciul AI e foarte solicitat acum. Încearcă mai târziu."
    end

    assistant = RepairAssistant.new(@session)
    assistant.ask(params[:question].to_s.strip, step: @session.current_step)
    AiBudget.record_call
    redirect_to @session
  rescue RepairAssistant::InvalidResponseError, StandardError => e
    redirect_to @session, alert: "Eroare AI: #{e.message}"
  end

  def upload_photo
    photo = @session.session_photos.build(step: @session.current_step)
    photo.image.attach(params[:image])
    if photo.save
      consume_photo_credit
      begin
        RepairAssistant.new(@session).ask(
          nil,
          photo_blob: photo.image.blob,
          step:       @session.current_step
        )
      rescue RubyLLM::ServiceUnavailableError
        # Gemini overloaded — photo saved, AI will be available on next upload or manual ask
      rescue StandardError => e
        Rails.logger.error "RepairAssistant#ask failed: #{e.class}: #{e.message}"
      end
    else
      redirect_to @session, alert: photo.errors.full_messages.to_sentence and return
    end
    redirect_to @session
  end

  # Save a finished session to an account. Logged-in users save immediately;
  # guests are sent to registration with the session stashed, and the import
  # runs right after the account is created (RegistrationsController).
  def save
    if authenticated?
      @session.save_for!(current_user)
      redirect_to ai_interactions_path, notice: "Ghidul și conversația au fost salvate în contul tău."
    else
      session[:save_repair_session_id] = @session.id
      redirect_to new_registration_path, notice: "Creează un cont ca să salvezi ghidul și conversația cu AI."
    end
  end

  private

  def set_guide
    @guide = Guide.find_by_slug!(params[:guide_slug])
  end

  # Informational guides (dangerous/legally restricted work) can be read but not
  # run as a step-by-step session — redirect any start attempt back to the guide.
  def block_informational_guide
    return if @guide.startable?

    redirect_to guide_path(@guide),
                alert: "Această lucrare necesită un specialist autorizat și nu poate fi parcursă ca sesiune pas cu pas."
  end

  # Repair sessions are anonymous and addressed by sequential id, so we authorize
  # by the per-session token the browser was handed at create time. A session the
  # current browser does not own is treated as non-existent (404) — this blocks
  # IDOR enumeration (viewing/driving/saving someone else's session).
  def set_session
    @session = RepairSession.find(params[:id])
    raise ActiveRecord::RecordNotFound unless owns_repair_session?(@session)
  end

  def remembered_repair_tokens
    Array(session[:repair_session_tokens])
  end

  def remember_repair_session(repair_session)
    # Cap the list so the cookie can't grow without bound.
    session[:repair_session_tokens] = (remembered_repair_tokens + [ repair_session.session_token ]).last(50)
  end

  def owns_repair_session?(repair_session)
    remembered_repair_tokens.include?(repair_session.session_token)
  end
end
