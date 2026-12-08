module Admin
  class SpecialistsController < BaseController
    before_action :set_profile, only: %i[show edit update approve reject suspend toggle_featured destroy]

    def index
      @profiles = SpecialistProfile.includes(:user).order(status: :asc, created_at: :desc)
      @profiles = @profiles.where(status: params[:status]) if SpecialistProfile.statuses.key?(params[:status])
    end

    def show
      @approvals = @profile.guide_approvals.includes(:guide).order(created_at: :desc)
    end

    def new
      @profile = SpecialistProfile.new
      # Registered users who don't yet have a specialist profile.
      @available_users = User.where.missing(:specialist_profile).order(:email_address)
    end

    def create
      user = User.find_by(id: params.dig(:specialist_profile, :user_id))
      @profile = SpecialistProfile.new(profile_params.merge(user: user))
      apply_approval_metadata(@profile)

      if user && @profile.save
        redirect_to admin_specialist_path(@profile), notice: "Specialist creat."
      else
        @profile.errors.add(:user, "nu a fost găsit") unless user
        @available_users = User.where.missing(:specialist_profile).order(:email_address)
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      @profile.assign_attributes(profile_params)
      apply_approval_metadata(@profile)
      if @profile.save
        redirect_to admin_specialist_path(@profile), notice: "Specialist actualizat."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def approve
      @profile.approve!(current_user)
      notify_specialist { SpecialistMailer.approved(@profile) }
      redirect_to admin_specialist_path(@profile), notice: "Specialist aprobat."
    end

    def reject
      @profile.update!(status: :rejected)
      notify_specialist { SpecialistMailer.rejected(@profile) }
      redirect_to admin_specialist_path(@profile), notice: "Cerere respinsă."
    end

    def suspend
      @profile.update!(status: :suspended)
      notify_specialist { SpecialistMailer.suspended(@profile) }
      redirect_to admin_specialist_path(@profile), notice: "Specialist suspendat."
    end

    def toggle_featured
      @profile.update!(featured: !@profile.featured?)
      redirect_to admin_specialist_path(@profile),
                  notice: @profile.featured? ? "Promovat." : "Scos din promovați."
    end

    def destroy
      @profile.destroy
      redirect_to admin_specialists_path, notice: "Profil șters."
    end

    private

    # Deliver a specialist-activity email only if the recipient opted in.
    def notify_specialist
      yield.deliver_later if @profile.user.notify?("specialist")
    end

    # URLs carry the slug (SpecialistProfile#to_param), so look up by slug.
    def set_profile
      @profile = SpecialistProfile.find_by!(slug: params[:id])
    end

    def profile_params
      params.require(:specialist_profile).permit(
        :display_name, :category, :credential_type, :county, :accepts_leads,
        :phone, :phone_public, :website, :address, :description, :status, :featured, credentials: []
      )
    end

    # When an admin sets the status to approved, stamp who/when (idempotently).
    def apply_approval_metadata(profile)
      if profile.approved? && profile.approved_at.blank?
        profile.approved_at = Time.current
        profile.approved_by = current_user
      end
    end
  end
end
