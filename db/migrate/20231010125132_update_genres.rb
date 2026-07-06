class UpdateGenres < ActiveRecord::Migration[7.1]
  def change
    change_table :genres do |t|
      t.string :source
      t.string :external_id
    end
  end
end
