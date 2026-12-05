class SharedQuestionsController < ApplicationController
  before_action :set_question, only: %i[show vote]

  # "Ce au mai întrebat alții" — public, SEO-indexable list of shared Q&A.
  def index
    @questions = AiInteraction.public_shared.includes(:matched_guide).limit(100)
  end

  def show
    @guide = @question.matched_guide
  end

  # Like / dislike. One vote per visitor per question, tracked in the session so
  # no extra table is needed. Auto-hides at the admin dislike threshold.
  def vote
    if already_voted?(@question.id)
      return render json: { error: "Ai votat deja." }, status: :unprocessable_entity
    end

    if @question.register_vote(params[:kind])
      mark_voted(@question.id)
      render json: {
        likes:    @question.likes_count,
        dislikes: @question.dislikes_count,
        hidden:   @question.hidden?
      }
    else
      render json: { error: "Vot invalid." }, status: :unprocessable_entity
    end
  end

  private

  def set_question
    @question = AiInteraction.public_shared.find(params[:id])
  end

  def voted_ids
    session[:voted_questions] ||= []
  end

  def already_voted?(id)
    voted_ids.include?(id)
  end

  def mark_voted(id)
    session[:voted_questions] = voted_ids + [ id ]
  end
end
