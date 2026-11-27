class AddDescriptionToGuides < ActiveRecord::Migration[8.1]
  def change
    add_column :guides, :description, :text
  end
end
