class AddResponseToAiCalls < ActiveRecord::Migration[8.1]
  def change
    add_column :ai_calls, :response, :jsonb
  end
end
