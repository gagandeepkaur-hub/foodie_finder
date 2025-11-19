class Recipe < ApplicationRecord
  # Associations
  belongs_to :cuisine_type
  has_many :recipe_ingredients, dependent: :destroy
  has_many :ingredients, through: :recipe_ingredients
  has_many :reviews, as: :reviewable, dependent: :destroy

  # Validations
  validates :title, presence: true, length: { minimum: 3, maximum: 200 }
  validates :api_id, uniqueness: true, allow_nil: true
  validates :ready_in_minutes, numericality: { greater_than: 0 }, allow_nil: true
  validates :servings, numericality: { greater_than: 0 }, allow_nil: true
  validates :cuisine_type, presence: true

  # Scopes
  scope :by_cuisine, ->(cuisine_id) { where(cuisine_type_id: cuisine_id) }
  scope :quick_meals, -> { where('ready_in_minutes <= ?', 30) }

  # Instance methods
  def average_rating
    return 0 if reviews.empty?
    reviews.average(:rating).round(1)
  end

  def self.search(query)
    if query.present?
      where('title LIKE ? OR summary LIKE ?', "%#{query}%", "%#{query}%")
    else
      all
    end
  end
end