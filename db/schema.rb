# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# Note that this schema.rb definition is the authoritative source for your
# database schema. If you need to create the application database on another
# system, you should be using db:schema:load, not running all the migrations
# from scratch. The latter is a flawed and unsustainable approach (the more migrations
# you'll amass, the slower it'll run and the greater likelihood for issues).
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 2026_02_16_150100) do

  create_table "backtest_runs", force: :cascade do |t|
    t.integer "strategy_id", null: false
    t.string "symbol", null: false
    t.date "start_date", null: false
    t.date "end_date", null: false
    t.decimal "return_rate", precision: 10, scale: 4, null: false
    t.decimal "initial_capital", precision: 15, scale: 2, null: false
    t.decimal "final_capital", precision: 15, scale: 2, null: false
    t.text "parameters", default: "{}", null: false
    t.datetime "executed_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["strategy_id", "executed_at"], name: "index_backtest_runs_on_strategy_id_and_executed_at"
    t.index ["strategy_id"], name: "index_backtest_runs_on_strategy_id"
  end

  create_table "strategies", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.text "description"
    t.text "default_params", default: "{}", null: false
    t.text "last_params", default: "{}", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_strategies_on_slug", unique: true
  end

end
