class CuisineType < ApplicationRecord
  # Associations
  has_many :recipes, dependent: :destroy
  has_many :restaurants, dependent: :destroy

  # Validations
  validates :name, presence: true, uniqueness: true, length: { minimum: 2, maximum: 50 }

  # Instance methods
  def total_items
    recipes.count + restaurants.count
  end
end