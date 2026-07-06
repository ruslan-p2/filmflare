class ContentType < ApplicationRecord
  EXISTING_CONTENT_NAMES = %w(movie tv_show video anime cartoon).freeze

  has_many :user_preferences

  validates :name, uniqueness: true, inclusion: EXISTING_CONTENT_NAMES
end
