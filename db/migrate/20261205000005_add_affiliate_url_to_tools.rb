class AddAffiliateUrlToTools < ActiveRecord::Migration[8.1]
  def change
    # Optional affiliate link to a partner shop for this tool/material.
    add_column :tools, :affiliate_url, :string
  end
end
