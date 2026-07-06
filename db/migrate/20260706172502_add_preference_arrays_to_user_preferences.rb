class AddPreferenceArraysToUserPreferences < ActiveRecord::Migration[7.1]
  def change
    add_column :user_preferences, :genre_ids, :integer, array: true, default: [], null: false
    add_column :user_preferences, :content_type_ids, :integer, array: true, default: [], null: false
    add_reference :user_preferences, :platform, foreign_key: true

    add_index :user_preferences, :genre_ids, using: :gin
    add_index :user_preferences, :content_type_ids, using: :gin
  end
end
