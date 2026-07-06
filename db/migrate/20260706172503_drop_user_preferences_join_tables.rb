class DropUserPreferencesJoinTables < ActiveRecord::Migration[7.1]
  def change
    drop_table :user_preferences_genres do |t|
      t.belongs_to :user_preference
      t.belongs_to :genre

      t.timestamps
    end

    drop_table :user_preferences_content_types do |t|
      t.belongs_to :user_preference
      t.belongs_to :content_type

      t.timestamps
    end
  end
end
