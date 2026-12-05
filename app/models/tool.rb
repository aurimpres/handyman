class Tool < ApplicationRecord
  has_many :guide_tools, dependent: :destroy
  has_many :guides, through: :guide_tools

  enum :category, {
    electrice: "electrice",
    instalatii: "instalatii",
    masurare: "masurare",
    generale: "generale"
  }

  validates :name, presence: true, uniqueness: true
  validates :category, presence: true
  validates :affiliate_url, format: { with: %r{\Ahttps?://.+\z}i, message: "trebuie să înceapă cu http:// sau https://" },
                            allow_blank: true

  scope :with_affiliate, -> { where.not(affiliate_url: [ nil, "" ]) }
end
