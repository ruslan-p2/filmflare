class CreatePlatforms < ActiveRecord::Migration[7.1]
  def change
    create_table :platforms do |t|
      t.string :name
      t.string :source
      t.string :external_id

      t.timestamps
    end

    add_index :platforms, :external_id
  end
end
