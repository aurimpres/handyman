module Admin
  class SpecialistsController < BaseController
    before_action :set_profile, only: %i[show approve reject suspend toggle_featured destroy]

    def index
      @profiles = SpecialistProfile.includes(:user).order(status: :asc, created_at: :desc)
      @profiles = @profiles.where(status: params[:status]) if SpecialistProfile.statuses.key?(params[:status])
    end

    def show
      @approvals = @profile.guide_approvals.includes(:guide).order(created_at: :desc)
    end

    def approve
      @profile.approve!(current_user)
      SpecialistMailer.approved(@profile).deliver_later
      redirect_to admin_specialist_path(@profile), notice: "Specialist aprobat."
    end

    def reject
      @profile.update!(status: :rejected)
      redirect_to admin_specialist_path(@profile), notice: "Cerere respinsă."
    end

    def suspend
      @profile.update!(status: :suspended)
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

    # URLs carry the slug (SpecialistProfile#to_param), so look up by slug.
    def set_profile
      @profile = SpecialistProfile.find_by!(slug: params[:id])
    end
  end
end
