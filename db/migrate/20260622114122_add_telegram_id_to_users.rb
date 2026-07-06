class AddTelegramIdToUsers < ActiveRecord::Migration[7.1]
  def change
    add_column :users, :telegram_id, :bigint
    add_index :users, :telegram_id, unique: true
  end
end
