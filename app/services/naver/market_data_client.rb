require 'json'
require 'net/http'
require 'uri'

module Naver
  class MarketDataClient
    class ApiError < StandardError; end

    DEFAULT_BASE_URL = 'https://openapi.naver.com'.freeze

    def initialize(base_url: ENV['NAVER_INVEST_API_BASE_URL'] || DEFAULT_BASE_URL,
                   client_id: ENV['NAVER_INVEST_CLIENT_ID'],
                   client_secret: ENV['NAVER_INVEST_CLIENT_SECRET'],
                   allow_mock_fallback: ENV.fetch('ALLOW_MOCK_NAVER_DATA', default_allow_mock_fallback))
      @base_url = base_url
      @client_id = client_id
      @client_secret = client_secret
      @allow_mock_fallback = truthy?(allow_mock_fallback)
    end

    # Naver 투자 API 연동 지점.
    # 실제 스펙에 맞춰 endpoint/headers/response mapping을 조정하면 된다.
    def price_series(symbol:, start_date:, end_date:)
      unless credentials_present?
        return mock_series(symbol: symbol, start_date: start_date, end_date: end_date) if @allow_mock_fallback
        raise ApiError, 'NAVER API credentials are missing.'
      end

      response = request_prices(symbol: symbol, start_date: start_date, end_date: end_date)
      unless response.is_a?(Net::HTTPSuccess)
        return mock_series(symbol: symbol, start_date: start_date, end_date: end_date) if @allow_mock_fallback
        raise ApiError, "NAVER API request failed with status #{response.code}."
      end

      payload = JSON.parse(response.body)
      map_price_rows(payload)
    rescue ApiError
      raise
    rescue StandardError => e
      return mock_series(symbol: symbol, start_date: start_date, end_date: end_date) if @allow_mock_fallback
      raise ApiError, "NAVER API processing failed: #{e.message}"
    end

    private

    def default_allow_mock_fallback
      defined?(Rails) ? (!Rails.env.production?).to_s : 'true'
    end

    def truthy?(value)
      %w[1 true yes on].include?(value.to_s.downcase)
    end

    def credentials_present?
      @client_id.to_s != '' && @client_secret.to_s != ''
    end

    def request_prices(symbol:, start_date:, end_date:)
      uri = URI.parse("#{@base_url}/v1/invest/prices")
      uri.query = URI.encode_www_form(
        symbol: symbol,
        startDate: start_date.to_s,
        endDate: end_date.to_s
      )

      req = Net::HTTP::Get.new(uri)
      req['X-Naver-Client-Id'] = @client_id
      req['X-Naver-Client-Secret'] = @client_secret

      Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == 'https') do |http|
        http.request(req)
      end
    end

    def map_price_rows(payload)
      rows = payload['prices'] || []
      mapped = rows.filter_map do |row|
        close = row['close'].to_f
        next if close <= 0

        {
          date: Date.parse(row['date'].to_s),
          close: close
        }
      end.sort_by { |row| row[:date] }
      raise ApiError, 'NAVER API returned no valid price rows.' if mapped.empty?

      mapped
    end

    def mock_series(symbol:, start_date:, end_date:)
      start_at = Date.parse(start_date.to_s)
      end_at = Date.parse(end_date.to_s)
      days = trading_days_between(start_at, end_at)
      raise ApiError, 'Mock series has no trading days in range.' if days.empty?

      seed = symbol.to_s.each_byte.sum + start_at.jd + end_at.jd
      random = Random.new(seed)
      price = 50000 + random.rand(1..5000)

      days.map do |day|
        drift = random.rand(-0.015..0.02)
        price = (price * (1.0 + drift)).round(2)
        { date: day, close: [price, 1000.0].max }
      end
    end

    def trading_days_between(start_at, end_at)
      (start_at..end_at).select { |day| (1..5).include?(day.wday) }
    end
  end
end
