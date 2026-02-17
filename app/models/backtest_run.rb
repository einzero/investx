class BacktestRun < ApplicationRecord
  belongs_to :strategy

  serialize :parameters, JSON

  validates :symbol, :start_date, :end_date, :executed_at, presence: true
  validates :return_rate, :initial_capital, :final_capital, presence: true, numericality: true
end
