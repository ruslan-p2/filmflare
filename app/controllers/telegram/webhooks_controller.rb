require "open-uri"

module Telegram
  class WebhooksController < Telegram::Bot::UpdatesController
    include Telegram::Bot::UpdatesController::MessageContext
    include Telegram::Bot::UpdatesController::CallbackQueryContext

    include FetchPopularMovies
    include RedisEntitiesManagement # USER REQUESTS STATE MANAGEMENT. CURRENT DB: REDIS


    # TODO make modules out of each significant action: such as fetch popular movies, fetch_content_updates
    START_ALLOWED_CALLBACKS =
      %w[fetch_popular_movies! content_search content_updates_setup
        movies_filter_genre movies_filter_country movies_filter_period].freeze

    POPULAR_MOVIES_CALLBACKS = %w[popular_movies_type top_rated_movies_type].freeze

    FILTERS_CALLBACKS = %w[filters_genre filters_date filters_back filters_default].freeze

    # KEYBOARD_ITEMS_MAPPER = {
    #   start:
    # }.freeze

    def initialize(bot = nil, update = nil)
      super
      @payload = @_payload
    end

    def start!(word = nil, *other_words)
      dir = Rails.root.join("public", "greetings_picture.jpeg") # TODO: refactor
      # respond_with :photo, photo: File.open(dir) # TODO: uncomment

      create_user_request(action: __method__)
      prompt_custom_keyboard(:start, t("bot.greetings_msg"))
    end

    def callback_query(command)
      Rails.logger.info("processing callback query with data:")
      Rails.logger.info("============ #{command} ===============")
      Rails.logger.info("============ #{session} ===============")

      # binding.pry
      case command.to_s
      when *START_ALLOWED_CALLBACKS
        public_send(command)
      when *POPULAR_MOVIES_CALLBACKS
        fetch_popular_movies!(command)
      when *FILTERS_CALLBACKS
        select_data_filters(command)
      else
        return action_missing(command)
      end

      update_user_request(action: command)
    end

    def fetch_popular_movies!(data = nil, *other_data) # TODO: make each movie in one message like a slider
      if POPULAR_MOVIES_CALLBACKS.include?(data)
        save_context :fetch_popular_movies!
        # binding.pry
        select_data_filters
        # movies = FetchPopularMovies.new(data).perform
        # movies.each do |movie|
        #   respond_with :photo, photo: URI.open(movie[:poster]), caption: movie[:caption], parse_mode: :HTML
        # end
      else
        # save_context :fetch_popular_movies!
        prompt_custom_keyboard(:popular_movies_type, "Pick a search type")
      end
      # select_filters
    end

    def poll_answer(*args)
      binding.pry
      selected_opts_index = args[1]
      poll = $polls[args[0]]

      selected_options = poll.dig("poll", "options").values_at(*selected_opts_index).map { _1["text"] }
      # TODO : HERE IS THE NEXT STEP: CALL THE ACTION AND PASS FILTERS OR MOVE TO OTHER FILTERS AND ADD BUTTON TO
      # PROCEED WITH THE ACTION AND ALL PICKED FILTERS | NEED TO STORE REQUEST AND ALL FILTERS (AND NAME)
    end

    private

    def content_updates_setup
      # save_context :content_updates_setup! # TODO: use for keeping context of your preset before saving to db | be sure to use session for other filters data
      respond_with :message, text: t("bot.stub_content_info")
    end

    def content_search
      respond_with :message, text: t("bot.stub_content_info")
    end

    def action_missing(action, *_args)
      if action_type == :command
        respond_with :message,
          text: t("bot.action_missing.command", command: action_options[:command])
      else
        Rails.logger.error("============ action missing ===============")
        Rails.logger.error("============ #{action} ===============")
        Rails.logger.error("===========================")

        respond_with :message, text: t("bot.invalid.input")
      end
    end

    def select_data_filters(data = nil, *)
      case data
      when "filters_date"
        respond_with_undefined
      when "filters_genre"
        question = "What genres are you interested in?"
        options = Genre.select(:name, :priority).top_ten_popular.pluck(:name)

        send_poll(question: question, options: options, type: "genres", callback_action: "fetch_popular_movies!")
      when "filters_back"
        binding.pry
        callback_query(session["context"])
      when nil
        prompt_custom_keyboard(:popular_movies_filters, t("bot.filters.pick_filters"))
      else
        respond_with :message, text: "action not found #{data}"
      end
    end

    def prompt_custom_keyboard(type, message, *attrs)
      keyboard = case type
      when :start
        [
          [{text: t("bot.popular_movies.header"), callback_data: "fetch_popular_movies!"}],
          [{text: t("bot.content_search"), callback_data: "content_search"}],
          [{text: t("bot.fetching_content_updates"), callback_data: "content_updates_setup"}]
        ]
      when :user_preferences
        [
          [{text: t("bot.setup_preferences.preferences.genre"), callback_data: "preferences_genre"}],
          [{text: t("bot.setup_preferences.preferences.country"), callback_data: "preferences_country"}],
          [{text: t("bot.setup_preferences.preferences.content_type"), callback_data: "preferences_content_type"}]
        ]
      when :popular_movies_type
        [
          [{text: t("bot.popular_movies.search_type.popular"), callback_data: "popular_movies_type"}],
          [{text: t("bot.popular_movies.search_type.top_rated"), callback_data: "top_rated_movies_type"}]
        ]
      when :popular_movies_filters
        [
          [{text: "genres", callback_data: "filters_genre"}],
          [{text: "date", callback_data: "filters_date"}],
          [{text: "back", callback_data: "filters_back"}],
          [{text: "default filters", callback_data: "filters_default"}]
        ]
      when :genres_filter
        Genre.select(:name).map { |genre| [{text: genre.name}] }
      else
        pp "something went wrong in the custom keyboard section"
      end

      respond_with :message, text: message, reply_markup: {inline_keyboard: keyboard} # , attrs
    end

    def respond_with_undefined
      respond_with :message, text: t("bot.action_missing.command", command: "stubbed response")
    end

    def send_poll(question:, options:, type:, callback_action:)
      poll_message =
        respond_with :poll, question: question, options: options, allows_multiple_answers: true, is_anonymous: false
      poll = {"poll" => poll_message.dig("result", "poll"), "type" => type, "callback_action" => callback_action}

      update_user_request(action: "poll", poll_id: poll)
      create_poll_for_user
    end

  end
end
