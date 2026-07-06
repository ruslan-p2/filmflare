class CreateContentItems < ActiveRecord::Migration[7.1]
  def change
    create_table :content_items do |t|
      t.string :source, null: false        # "tmdb", "jikan", "youtube"
      t.string :external_id, null: false   # ID from the source API
      t.string :content_type, null: false  # "movie", "tv_show", "anime", "video", "cartoon"
      t.string :title, null: false
      t.jsonb :metadata, default: {}       # poster, overview, rating, release_date, etc.
      t.integer :tier, null: false         # 1=popular, 2=new_releases, 3=cached_search
      t.datetime :fetched_at
      t.datetime :expires_at

      t.timestamps
    end

    add_index :content_items, [:source, :external_id], unique: true
    add_index :content_items, [:content_type, :tier, :expires_at]
  end
end
