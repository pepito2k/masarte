class ApplicationController < ActionController::Base
  include Authentication
  allow_browser versions: :modern
  stale_when_importmap_changes

  private
    def parse_date(value, default = Date.current)
      Date.parse(value.to_s)
    rescue Date::Error
      default
    end
end
