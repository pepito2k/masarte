class ApplicationController < ActionController::Base
  include Authentication
  allow_browser versions: :modern
  stale_when_importmap_changes

  before_action :forbid_changes_for_readers
  helper_method :can_edit?

  private
    def can_edit?
      !Current.user&.read_only?
    end

    # Los usuarios de solo lectura pueden mirar todo, pero no abrir formularios ni guardar cambios.
    def forbid_changes_for_readers
      return if can_edit?
      return if request.get? && !action_name.in?(%w[new edit])

      redirect_back_or_to root_path, alert: "Tu usuario es de solo lectura: podés ver todo, pero no cambiar datos.", status: :see_other
    end

    def parse_date(value, default = Date.current)
      Date.parse(value.to_s)
    rescue Date::Error
      default
    end
end
