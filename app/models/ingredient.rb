class Ingredient < ApplicationRecord
  # Associations
  has_many :recipe_ingredients, dependent: :destroy
  has_many :recipes, through: :recipe_ingredients

  # Validations
  validates :name, presence: true, uniqueness: { case_sensitive: false }, length: { minimum: 2, maximum: 100 }

  # Normalize name before saving
  before_save :normalize_name

  private

  def normalize_name
    self.name = name.downcase.strip
  end
end