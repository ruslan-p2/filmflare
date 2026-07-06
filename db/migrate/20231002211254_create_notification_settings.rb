class CreateNotificationSettings < ActiveRecord::Migration[7.1]
  def change
    create_table :notification_settings do |t|
      t.belongs_to :user_preferences

      t.timestamps
    end
  end
end
