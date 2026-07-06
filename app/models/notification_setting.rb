class NotificationSetting < ApplicationRecord
  belongs_to :user_preference, foreign_key: "user_preferences_id"
end
