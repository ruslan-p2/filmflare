require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

Dotenv::Railtie.load

Telegram.bots_config = {
  default: ENV.fetch('TELEGRAM_BOT_TOKEN'),
  chat: {
    token: ENV.fetch('TELEGRAM_BOT_TOKEN'),
    username: ENV.fetch('TELEGRAM_BOT_NAME'), # to support commands with mentions (/help@ChatBot)
    server: ENV.fetch('TELEGRAM_BOT_SERVER'), # for Local Bot API Server
  }
}

module Filmflare
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 7.1

    # Please, see https://guides.rubyonrails.org/autoloading_and_reloading_constants.html#config-autoload-lib-ignore.
    config.autoload_lib(ignore: %w(assets tasks))

    config.redis_url = Rails.application.credentials[Rails.env.to_sym].redis_url
    config.hosts << "9cae-77-253-252-92.ngrok-free.app"

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")
  end
end
