class MedalsController < ApplicationController
  def show
    @month = (Date.strptime(params[:mes].to_s, "%Y-%m") rescue Date.current).beginning_of_month
    @today = Date.current
    @configured = SalesGoal.configured?
    range = @month..[ @month.end_of_month, @today ].min
    @days = range.first <= range.last ? SalesGoal.days(range).index_by(&:date) : {}
    @counts = SalesGoal::MEDALS.keys.index_with { |m| @days.values.count { |d| d.medal == m } }
    @streak = SalesGoal.streak(@today)
    @best_streak = @days.any? ? SalesGoal.best_streak(range) : 0
  end
end
