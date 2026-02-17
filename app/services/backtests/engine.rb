module Backtests
  class Engine
    def initialize(strategy:, params:, client: Naver::MarketDataClient.new)
      @strategy = strategy
      @params = params
      @client = client
    end

    def run
      symbol = @params.fetch('symbol')
      start_date = Date.parse(@params.fetch('start_date').to_s)
      end_date = Date.parse(@params.fetch('end_date').to_s)
      initial_capital = @params.fetch('initial_capital').to_f

      series = @client.price_series(symbol: symbol, start_date: start_date, end_date: end_date)
      raise ArgumentError, '가격 데이터가 부족합니다.' if series.size < 2

      return_rate = case @strategy.slug
                    when 'buy-and-hold'
                      buy_and_hold_return(series)
                    when 'sma-crossover'
                      sma_crossover_return(series)
                    else
                      raise ArgumentError, "지원하지 않는 전략입니다: #{@strategy.slug}"
                    end

      final_capital = (initial_capital * (1.0 + return_rate / 100.0)).round(2)

      {
        symbol: symbol,
        start_date: start_date,
        end_date: end_date,
        return_rate: return_rate.round(4),
        initial_capital: initial_capital.round(2),
        final_capital: final_capital,
        parameters: @params,
        executed_at: Time.current
      }
    end

    private

    def buy_and_hold_return(series)
      first = series.first[:close]
      last = series.last[:close]
      ((last - first) / first) * 100.0
    end

    def sma_crossover_return(series)
      short_window = @params.fetch('short_window', 20).to_i
      long_window = @params.fetch('long_window', 60).to_i

      raise ArgumentError, 'short_window는 2 이상이어야 합니다.' if short_window < 2
      raise ArgumentError, 'long_window는 short_window보다 커야 합니다.' if long_window <= short_window
      raise ArgumentError, '가격 데이터 길이가 long_window보다 짧습니다.' if series.size < long_window + 1

      closes = series.map { |row| row[:close] }
      position = 0
      cumulative = 1.0

      (long_window...closes.size).each do |i|
        short_avg = closes[(i - short_window + 1)..i].sum / short_window
        long_avg = closes[(i - long_window + 1)..i].sum / long_window
        new_position = short_avg > long_avg ? 1 : 0

        daily_return = (closes[i] - closes[i - 1]) / closes[i - 1]
        cumulative *= (1.0 + daily_return * position)
        position = new_position
      end

      (cumulative - 1.0) * 100.0
    end
  end
end
