class CreateUserPreferencesGenres < ActiveRecord::Migration[7.1]
  def change
    create_table :user_preferences_genres do |t|
      t.belongs_to :user_preference
      t.belongs_to :genre

      t.timestamps
    end
  end
end
