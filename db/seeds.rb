POPULAR_GENRES = %w[Drama Comedy Romance Action Thriller Horror Adventure Mystery Crime Science\ Fiction].freeze
# top movie genres according to ChatGPT in 2022, would be used to sort first 10 popular genres

POPULAR_GENRES.each.with_index do |genre_name, priority|
  Genre.find_or_initialize_by(name: genre_name).tap do |genre|
    genre.priority = priority + 1
    genre.save!
  end
end
