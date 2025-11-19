class CreateRestaurants < ActiveRecord::Migration[8.0]
  def change
    create_table :restaurants do |t|
      t.string :name
      t.string :address
      t.string :city
      t.string :state
      t.string :zip_code
      t.string :phone
      t.decimal :latitude
      t.decimal :longitude
      t.references :cuisine_type, null: false, foreign_key: true

      t.timestamps
    end
  end
end
