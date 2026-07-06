class Platform < ApplicationRecord
  has_many :user_preferences

  validates :name, uniqueness: true
end
