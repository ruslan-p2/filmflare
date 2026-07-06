class ContentType < ApplicationRecord
  EXISTING_CONTENT_NAMES = %w(movie tv_show video anime cartoon).freeze

  validates :name, uniqueness: true, inclusion: EXISTING_CONTENT_NAMES
end
