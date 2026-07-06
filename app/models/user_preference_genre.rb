class UserPreferenceGenre < ApplicationRecord
  belongs_to :user_preference
  belongs_to :genre
end
