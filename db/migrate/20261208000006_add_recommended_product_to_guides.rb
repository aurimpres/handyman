class AddRecommendedProductToGuides < ActiveRecord::Migration[8.1]
  def change
    add_column :guides, :recommended_product, :string
    add_column :guides, :recommended_product_url, :string
  end
end
