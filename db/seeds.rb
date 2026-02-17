strategies = [
  {
    name: 'Buy and Hold',
    slug: 'buy-and-hold',
    description: '기간 동안 매수 후 보유하는 단순 전략',
    default_params: {
      'symbol' => '005930',
      'start_date' => (Date.today - 180).to_s,
      'end_date' => Date.today.to_s,
      'initial_capital' => 10000000
    }
  },
  {
    name: 'SMA Crossover',
    slug: 'sma-crossover',
    description: '단기/장기 이동평균의 교차를 이용해 매수/현금 비중을 결정',
    default_params: {
      'symbol' => '005930',
      'start_date' => (Date.today - 180).to_s,
      'end_date' => Date.today.to_s,
      'initial_capital' => 10000000,
      'short_window' => 20,
      'long_window' => 60
    }
  }
]

strategies.each do |attrs|
  strategy = Strategy.find_or_initialize_by(slug: attrs[:slug])
  strategy.assign_attributes(attrs)
  strategy.save!
end
