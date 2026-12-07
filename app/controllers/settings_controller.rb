class SettingsController < ApplicationController
  def edit
    @order_phones = Setting[:order_phones]
    @daily_goal = Setting[:daily_goal]
    @weekday_goals = SalesGoal::WEEKDAYS.keys.index_with { |w| Setting["goal_wday_#{w}"] }
    @thresholds = SalesGoal.thresholds
  end

  def update
    Setting[:order_phones] = params[:order_phones]
    Setting[:daily_goal] = money(params[:daily_goal])
    SalesGoal::WEEKDAYS.each_key { |w| Setting["goal_wday_#{w}"] = money(params.dig(:goal_wday, w.to_s)) }
    SalesGoal::DEFAULT_THRESHOLDS.each_key do |medal|
      value = params.dig(:medal, medal).to_s.strip
      Setting["medal_#{medal}"] = value.match?(/\A\d+(\.\d+)?\z/) ? value : ""
    end
    redirect_to more_path, notice: "Ajustes guardados."
  end

  private
    def money(value)
      value = value.to_s.strip.delete(".").tr(",", ".")
      value.match?(/\A\d+(\.\d+)?\z/) ? value : ""
    end
end
