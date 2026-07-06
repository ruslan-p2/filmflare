class AddColumnsToNotificationSettings < ActiveRecord::Migration[7.1]
  def change
    add_column :notification_settings, :frequency, :string
    add_column :notification_settings, :enabled, :boolean
  end
end
