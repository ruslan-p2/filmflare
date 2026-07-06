class AddPriorityToMovieGenres < ActiveRecord::Migration[7.1]
  def change
    add_column :genres, :priority, :integer
  end
end
