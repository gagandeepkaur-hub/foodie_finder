class Restaurant < ApplicationRecord
  # Associations
  belongs_to :cuisine_type
  has_many :reviews, as: :reviewable, dependent: :destroy

  # Validations
  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :city, presence: true
  validates :cuisine_type, presence: true
  validates :phone, format: { with: /\A\d{3}-\d{3}-\d{4}\z/, message: "must be in format: XXX-XXX-XXXX" }, allow_blank: true

  # Scopes
  scope :by_cuisine, ->(cuisine_id) { where(cuisine_type_id: cuisine_id) }
  scope :by_city, ->(city) { where(city: city) }

  # Instance methods
  def average_rating
    return 0 if reviews.empty?
    reviews.average(:rating).round(1)
  end

  def full_address
    "#{address}, #{city}, #{state} #{zip_code}"
  end

  def self.search(query)
    if query.present?
      where('name LIKE ? OR city LIKE ? OR address LIKE ?', "%#{query}%", "%#{query}%", "%#{query}%")
    else
      all
    end
  end
end
