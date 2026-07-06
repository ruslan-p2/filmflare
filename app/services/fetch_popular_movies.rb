class FetchPopularMovies
  EXPECTED_KEYS = {
    # 'TMDB'=> %w[request_type title original_language overview vote_average genre_ids poster_path media_type]
    'TMDB'=> %w[overview title release_date genre_ids poster_path]
  }.freeze

  TMDB_IMAGE_FETCHING_SOURCE = "https://image.tmdb.org/t/p/w500".freeze

  def initialize(filter_params)
    start_date = filter_params['start_date'] || Time.now - 3.days
    end_date = filter_params['end_date'] || Time.now
    language = filter_params['language'] || 'en-US' #TODO: only valid language types

    @params = { start_date: start_date, end_date: end_date, language: language }.compact
    @request_name = filter_params['request_name'] || 'popular_movies'
  end

  def perform
    log_attempt
    response = send_request
    decorate_response(response)
  end

  private

  def log_attempt
    Rails.logger.info("#{self.class.name} fetching movies with #{@params}")
  end

  def send_request  # TODO: map request when more than one content db
    ::TMDB::SendRequest.new(
      request_name: 'popular_movies',
      params: @params
    ).perform
  end

  def decorate_response(response)
    # TODO: shrinking response to 5 most recent items
    # img_sample: https://image.tmdb.org/t/p/w500/<poster_path>

    response['results'].first(5).map do |movie|
      movie = movie.slice(*EXPECTED_KEYS['TMDB'])
      genre_ids = movie.delete('genre_ids').map(&:to_s)
      genres = genre_name_id_pairs.select { |k, v|  genre_ids.include?(v)  }.keys

      caption =
        <<~EOS
        <B>#{movie['title']}</B> \n
        #{movie['overview']} \n
        <B> Genres: </B> #{genres.join(', ')}.
        <B> Release date:</B> #{movie['release_date']}
        EOS
      {
        poster: TMDB_IMAGE_FETCHING_SOURCE + movie['poster_path'],
        caption: caption
      }
    end
  end

  def genre_name_id_pairs
    # TODO: source select may be here
    @genre_pairs ||= Genre.pluck(:name, :external_id).to_h
  end
end
