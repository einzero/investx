class Strategy < ApplicationRecord
  has_many :backtest_runs, dependent: :destroy

  serialize :default_params, JSON
  serialize :last_params, JSON

  validates :name, :slug, presence: true
  validates :slug, uniqueness: true

  def to_param
    slug
  end

  def merged_params
    (default_params || {}).merge(last_params || {})
  end
end
