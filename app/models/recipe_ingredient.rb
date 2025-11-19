class RecipeIngredient < ApplicationRecord
  # Associations
  belongs_to :recipe
  belongs_to :ingredient

  # Validations
  validates :recipe, presence: true
  validates :ingredient, presence: true
  validates :amount, presence: true
end
