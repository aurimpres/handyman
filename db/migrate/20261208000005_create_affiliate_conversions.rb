class CreateAffiliateConversions < ActiveRecord::Migration[8.1]
  def change
    create_table :affiliate_conversions do |t|
      t.string   :network, null: false, default: "profitshare"
      t.string   :external_id, null: false            # profitshare commission/transaction id
      t.string   :order_id
      t.decimal  :commission_amount, precision: 10, scale: 2
      t.string   :currency, default: "RON"
      t.string   :status
      t.string   :advertiser
      t.datetime :converted_at
      t.jsonb    :raw, default: {}, null: false        # full postback payload
      t.timestamps
    end

    add_index :affiliate_conversions, %i[network external_id], unique: true
  end
end
