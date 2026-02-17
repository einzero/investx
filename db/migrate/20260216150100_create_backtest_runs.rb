class CreateBacktestRuns < ActiveRecord::Migration[5.2]
  def change
    create_table :backtest_runs do |t|
      t.references :strategy, null: false, foreign_key: true
      t.string :symbol, null: false
      t.date :start_date, null: false
      t.date :end_date, null: false
      t.decimal :return_rate, precision: 10, scale: 4, null: false
      t.decimal :initial_capital, precision: 15, scale: 2, null: false
      t.decimal :final_capital, precision: 15, scale: 2, null: false
      t.text :parameters, null: false, default: '{}'
      t.datetime :executed_at, null: false

      t.timestamps
    end

    add_index :backtest_runs, [:strategy_id, :executed_at]
  end
end
