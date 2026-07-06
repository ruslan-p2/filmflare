require "httparty"

module TMDB
  class SendRequest
    include HTTParty

    class RequestNotFound < StandardError; end

    BASE_URI = "https://api.themoviedb.org/3/".freeze

    REQUEST_MAPPER = {
      "top_rated_movies" => {url: "movie/top_rated", method: :get},
      "popular_movies" => {url: "movie/popular", method: :get}, # TODO: response processor for each element??
      "old_popular_movies" => {url: "trending/movie/day", method: :get}, # TODO: pick best
      "movie_genres" => {url: "genre/movie/list", method: :get}
    }

    def initialize(request_name:, params:)
      @request_name = request_name
      @params = params
      @request_attrs = REQUEST_MAPPER[@request_name]
    end


    def perform
      log_request
      self.send("#{@request_attrs[:method]}_request")
    end

    private

    def log_request
      Rails.logger.info("SENDING REQUEST TO TMDB: #{@request_name} \n params: #{@params}")
    end

    def get_request
      HTTParty.get(
        request_url,
        query: {api_key: ENV.fetch("TMDB_API_KEY"), language: "en-US"},
        headers: {"Content-Type" => "application/json"}
      )
    end

    def post_request
      # stub
    end

    def request_url
      raise RequestNotFound unless @request_attrs

      BASE_URI + @request_attrs[:url]
    end
  end
end


#query Query {
#   allPlanets {
#     planets {
#       name
#       population
#       terrains
#       climates
#     }
#   }
# }