class Genre < ApplicationRecord
  has_many :user_preferences

  validates :name, uniqueness: true

  scope :top_ten_popular, -> { where.not(priority: nil).limit(10).order(priority: :asc) }
end
