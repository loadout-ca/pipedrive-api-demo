require_relative "boot"

require "rails/all"

Bundler.require(*Rails.groups)

module PipedriveApiDemo
  class Application < Rails::Application
    config.load_defaults 8.0
    config.autoload_lib(ignore: %w(assets tasks))
    config.time_zone = "UTC"
    config.i18n.default_locale = :en
    
    # Pipedrive API Configuration
    config.pipedrive = {
      api_base_url: ENV.fetch("PIPEDRIVE_API_BASE_URL", "https://api.pipedrive.com/v1"),
      api_token: ENV.fetch("PIPEDRIVE_API_TOKEN", ""),
      company_domain: ENV.fetch("PIPEDRIVE_COMPANY_DOMAIN", "")
    }
  end
end
