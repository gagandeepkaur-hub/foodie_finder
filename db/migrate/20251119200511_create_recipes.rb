class CreateRecipes < ActiveRecord::Migration[8.0]
  def change
    create_table :recipes do |t|
      t.string :title
      t.integer :api_id
      t.integer :ready_in_minutes
      t.integer :servings
      t.string :image_url
      t.text :summary
      t.text :instructions
      t.references :cuisine_type, null: false, foreign_key: true

      t.timestamps
    end
  end
end
