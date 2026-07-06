module TMDB
  module Genres
    class SyncGenresList
      EXPECTED_KEYS =
      def initialize; end

      def perform
        response = send_request
        populate_db(response)
      end

      private

      def send_request
        ::TMDB::SendRequest.new(request_name: 'movie_genres', params: []).perform
      end

      def populate_db(res)
        keys = %[id name]

        res['genres'].each do |record|
          record.slice(*keys)

          Genre.create!(name: record['name'], external_id: record['id'], source: 'TMDB')
        end
      end
    end
  end
end
