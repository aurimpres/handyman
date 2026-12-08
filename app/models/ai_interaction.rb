class AiInteraction < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :matched_guide, class_name: "Guide", optional: true
  has_many :job_requests, dependent: :nullify

  KINDS = %w[text photo].freeze

  validates :kind, inclusion: { in: KINDS }

  # Public, moderated Q&A — ordered by net rating, then recency.
  scope :public_shared, lambda {
    where(shared: true, hidden: false)
      .order(Arel.sql("(likes_count - dislikes_count) DESC"), shared_at: :desc)
  }

  # Shown on a guide page: only entries matched to that guide.
  scope :for_guide, ->(guide) { where(matched_guide_id: guide.id) }

  def net_score
    likes_count - dislikes_count
  end

  # Sharing is only allowed when the AI gave a usable ("ok") answer — this gates
  # off-topic / inappropriate photos without ever storing the image.
  def shareable?
    status == "ok"
  end

  def share!
    return false unless shareable?
    update(shared: true, shared_at: Time.current)
  end

  def unshare!
    update(shared: false, shared_at: nil)
  end

  # Records a vote and auto-hides once dislikes reach the admin-configured threshold.
  def register_vote(kind)
    case kind.to_s
    when "like"    then increment!(:likes_count)
    when "dislike" then increment!(:dislikes_count)
    else return false
    end
    auto_hide_if_disliked!
    true
  end

  private

  def auto_hide_if_disliked!
    threshold = Setting.dislike_threshold
    update_column(:hidden, true) if !hidden? && threshold.positive? && dislikes_count >= threshold
  end
end
