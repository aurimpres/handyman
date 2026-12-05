class AddHistoryCaptureFields < ActiveRecord::Migration[8.1]
  def change
    # Store the user's question alongside the AI answer so a session's Q&A can be
    # imported into private history (AiInteraction) when the user saves the guide.
    add_column :ai_calls, :prompt, :text

    # Guards against importing the same anonymous session's conversation twice.
    add_column :repair_sessions, :saved_at, :datetime
  end
end
