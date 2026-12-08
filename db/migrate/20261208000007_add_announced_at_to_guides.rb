class AddAnnouncedAtToGuides < ActiveRecord::Migration[8.1]
  def change
    add_column :guides, :announced_at, :datetime
  end
end
