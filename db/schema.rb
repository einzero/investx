# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_02_16_150100) do
  create_table "backtest_runs", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.date "end_date", null: false
    t.datetime "executed_at", precision: nil, null: false
    t.decimal "final_capital", precision: 15, scale: 2, null: false
    t.decimal "initial_capital", precision: 15, scale: 2, null: false
    t.text "parameters", default: "{}", null: false
    t.decimal "return_rate", precision: 10, scale: 4, null: false
    t.date "start_date", null: false
    t.integer "strategy_id", null: false
    t.string "symbol", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["strategy_id", "executed_at"], name: "index_backtest_runs_on_strategy_id_and_executed_at"
    t.index ["strategy_id"], name: "index_backtest_runs_on_strategy_id"
  end

  create_table "strategies", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.text "default_params", default: "{}", null: false
    t.text "description"
    t.text "last_params", default: "{}", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["slug"], name: "index_strategies_on_slug", unique: true
  end

  add_foreign_key "backtest_runs", "strategies"
end
