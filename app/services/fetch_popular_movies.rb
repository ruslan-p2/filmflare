class FetchPopularMovies
  EXPECTED_KEYS = {
    'TMDB'=> %w[title original_language overview vote_average genre_ids poster_path media_type]
  }.freeze

  def initialize(filter_params)
    start_date = filter_params['start_date']
    end_date = filter_params['end_date']
    language = filter_params['language'] || 'en-US' #TODO: only valid language types

    @params = { start_date: start_date, end_date: end_date, language: language }.compact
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

  def send_request
    ::TMDB::SendRequest.new(
      request_name: 'popular_movies',
      params: @params
    ).perform
  end

  def decorate_response(response)
    response['results'].map do |movie|
      movie = movie.slice(*EXPECTED_KEYS['TMDB'])
      genre_ids = movie.delete('genre_ids').map(&:to_s)
      movie['genres'] = genre_name_id_pairs.select { |k, v|  genre_ids.include?(v)  }.keys
      movie
    end
  end

  def genre_name_id_pairs
    # TODO: source select may be here
    @genre_pairs ||= Genre.pluck(:name, :external_id).to_h
  end
end
