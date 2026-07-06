require 'uri'
require 'net/http'

class MakeACall
  def initialize
  end

  def perform
    url = URI("https://api.themoviedb.org/3/authentication?api_key=#{ENV.fetch('TMDB_API_KEY')}")

    http = Net::HTTP.new(url.host, url.port)
    http.use_ssl = true

    request = Net::HTTP::Get.new(url)

    response = http.request(request)
    puts response.read_body

    ENV["SESSION_ID"]=response
  end
end