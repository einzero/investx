class CreateStrategies < ActiveRecord::Migration[5.2]
  def change
    create_table :strategies do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.text :description
      t.text :default_params, null: false, default: '{}'
      t.text :last_params, null: false, default: '{}'

      t.timestamps
    end

    add_index :strategies, :slug, unique: true
  end
end
