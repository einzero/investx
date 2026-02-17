class DashboardController < ApplicationController
  def index
    @strategies = Strategy.order(:name)
    @latest_runs = BacktestRun.where(id: BacktestRun.select('MAX(id)').group(:strategy_id)).index_by(&:strategy_id)
  end
end
