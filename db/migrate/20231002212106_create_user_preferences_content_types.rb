class CreateUserPreferencesContentTypes < ActiveRecord::Migration[7.1]
  def change
    create_table :user_preferences_content_types do |t|
      t.belongs_to :user_preference
      t.belongs_to :content_type

      t.timestamps
    end
  end
end
