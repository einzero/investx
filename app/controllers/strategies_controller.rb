class StrategiesController < ApplicationController
  before_action :set_strategy

  def show
    @params = @strategy.merged_params
    @latest_run = @strategy.backtest_runs.order(executed_at: :desc).first
  end

  def backtest
    submitted = strategy_params.to_h
    merged = @strategy.merged_params.merge(submitted).compact

    normalize_params!(merged)

    result = Backtests::Engine.new(strategy: @strategy, params: merged).run

    ActiveRecord::Base.transaction do
      @strategy.update!(last_params: merged)
      @strategy.backtest_runs.create!(result)
    end

    redirect_to strategy_path(@strategy), notice: '백테스트가 완료되었습니다.'
  rescue ArgumentError, ActiveRecord::RecordInvalid => e
    render_backtest_error(submitted, e.message, :unprocessable_entity)
  rescue Naver::MarketDataClient::ApiError => e
    render_backtest_error(submitted, e.message, :service_unavailable)
  end

  private

  def set_strategy
    @strategy = Strategy.find_by!(slug: params[:slug])
  end

  def strategy_params
    params.require(:strategy).permit(:symbol, :start_date, :end_date, :initial_capital, :short_window, :long_window)
  end

  def normalize_params!(params_hash)
    params_hash['symbol'] = params_hash['symbol'].to_s.strip
    params_hash['start_date'] = Date.parse(params_hash['start_date'].to_s).to_s
    params_hash['end_date'] = Date.parse(params_hash['end_date'].to_s).to_s
    params_hash['initial_capital'] = params_hash['initial_capital'].to_f

    if @strategy.slug == 'sma-crossover'
      params_hash['short_window'] = params_hash['short_window'].to_i
      params_hash['long_window'] = params_hash['long_window'].to_i
    end

    raise ArgumentError, 'start_date는 end_date보다 이전이어야 합니다.' if params_hash['start_date'] > params_hash['end_date']
    raise ArgumentError, 'initial_capital은 0보다 커야 합니다.' if params_hash['initial_capital'] <= 0
  end

  def render_backtest_error(submitted, message, status)
    @params = @strategy.merged_params.merge(submitted || {})
    @latest_run = @strategy.backtest_runs.order(executed_at: :desc).first
    flash.now[:alert] = "백테스트 실행 실패: #{message}"
    render :show, status: status
  end
end
