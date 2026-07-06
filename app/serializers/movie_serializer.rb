class MovieSerializer < ActiveModel::Serializer
  attributes :title, :original_language, :overview, :vote_average, :genre_ids
end
