class AiInteractionsController < ApplicationController
  before_action :require_authentication
  before_action :set_interaction, only: %i[update destroy]

  # "Întrebările mele" — the user's private AI history.
  def index
    @interactions = current_user.ai_interactions
                                .includes(:matched_guide)
                                .order(created_at: :desc)
  end

  # Toggle public sharing. Sharing is gated by `shareable?` (AI verdict "ok").
  def update
    if params[:shared] == "false" || params[:shared] == false
      @interaction.unshare!
      notice = "Întrebarea a fost retrasă din public."
    elsif @interaction.share!
      notice = "Întrebarea ta e acum publică."
    else
      return redirect_to ai_interactions_path,
                         alert: "Doar răspunsurile clare pot fi făcute publice."
    end
    redirect_to ai_interactions_path, notice: notice
  end

  def destroy
    @interaction.destroy
    redirect_to ai_interactions_path, notice: "Întrebare ștearsă."
  end

  # GDPR "șterge tot" — wipes the user's whole history, shared included.
  def destroy_all
    current_user.ai_interactions.destroy_all
    redirect_to ai_interactions_path, notice: "Tot istoricul a fost șters."
  end

  private

  def set_interaction
    @interaction = current_user.ai_interactions.find(params[:id])
  end
end
