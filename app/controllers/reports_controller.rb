class ReportsController < ApplicationController
  def show
    @report = SalesReport.new(period: params[:periodo], from: params[:desde], to: params[:hasta])
    @chart = @report.chart
    @by_product = @report.by_product
    @by_category = @report.by_category
    @by_client = @report.by_client
    @medal_counts = SalesGoal.medal_counts(@report.range) if SalesGoal.configured?
  end
end
