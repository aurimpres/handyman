module Admin
  class AiInteractionsController < BaseController
    before_action :set_interaction, only: %i[destroy toggle_hidden]

    # Moderation queue — all shared Q&A, newest first.
    def index
      @interactions = AiInteraction.where(shared: true)
                                   .includes(:user, :matched_guide)
                                   .order(created_at: :desc)
    end

    def toggle_hidden
      @interaction.update(hidden: !@interaction.hidden?)
      redirect_to admin_ai_interactions_path,
                  notice: @interaction.hidden? ? "Întrebare ascunsă." : "Întrebare re-afișată."
    end

    def destroy
      @interaction.destroy
      redirect_to admin_ai_interactions_path, notice: "Întrebare ștearsă."
    end

    private

    def set_interaction
      @interaction = AiInteraction.find(params[:id])
    end
  end
end
