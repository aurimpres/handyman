class RepairSession < ApplicationRecord
  belongs_to :guide
  has_many :session_photos, dependent: :destroy
  has_many :ai_calls, dependent: :destroy

  enum :status, { active: "active", stopped: "stopped", completed: "completed" }

  before_validation :generate_session_token, on: :create

  validates :session_token, presence: true, uniqueness: true
  validates :status, presence: true

  def current_step
    guide.steps.find_by(position: current_step_position)
  end

  def advance!
    next_pos = current_step_position + 1
    if next_pos > guide.steps.maximum(:position).to_i
      update!(status: :completed)
    else
      update!(current_step_position: next_pos)
    end
  end

  def retreat!
    return if current_step_position <= 1
    update!(current_step_position: current_step_position - 1)
  end

  def stop!(reason: nil)
    update!(status: :stopped)
  end

  def has_conversation?
    ai_calls.where.not(response: nil).exists?
  end

  # Attaches this (anonymous) session to a user: favorites the guide and imports
  # the AI conversation into the user's private history. Idempotent via saved_at.
  def save_for!(user)
    return false if saved_at?

    transaction do
      user.favorites.find_or_create_by(guide: guide)
      import_conversation_for(user)
      update!(saved_at: Time.current)
    end
    true
  end

  def gate_confirmed_for?(step)
    confirmed_gates.include?(step.position.to_s)
  end

  def confirm_gate!(step)
    gates = confirmed_gates + [step.position.to_s]
    update!(confirmed_gates: gates.uniq)
  end

  private

  def import_conversation_for(user)
    ai_calls.where.not(response: nil).order(:created_at).each do |call|
      resp   = call.response
      answer = resp["answer"].to_s
      next if answer.blank?

      user.ai_interactions.create!(
        kind:             call.call_type == "vision" ? "photo" : "text",
        query_text:       call.prompt.presence || resp["identified"].presence,
        answer_text:      answer,
        # On-topic guidance from inside a guide — shareable. (The "ok" gate only
        # exists to block off-topic/inappropriate photo identifications.)
        status:           "ok",
        matched_guide_id: guide_id
      )
    end
  end

  def generate_session_token
    self.session_token ||= SecureRandom.urlsafe_base64(24)
  end
end
