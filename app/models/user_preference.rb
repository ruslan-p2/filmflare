class UserPreference < ApplicationRecord
  belongs_to :user
  belongs_to :platform, optional: true
  has_many :notification_settings, foreign_key: "user_preferences_id", dependent: :destroy

  def content_types
    ContentType.where(id: content_type_ids)
  end

  def genres
    Genre.where(id: genre_ids)
  end
end
