class MoviesController < ApplicationController
  def fetch_popular_movies
    movies = FetchPopularMovies.new(params.permit(:start_date, :end_date)).perform

    render json: movies
  end
end
