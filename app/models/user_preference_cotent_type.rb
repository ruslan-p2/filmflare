class UserPreferenceContentType < ApplicationRecord
  belongs_to :user_preference
  belongs_to :content_type
end
