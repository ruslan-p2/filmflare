class CreateUserPreferences < ActiveRecord::Migration[7.1]
  def change
    create_table :user_preferences do |t|
      t.belongs_to :user

      t.timestamps
    end
  end
end
