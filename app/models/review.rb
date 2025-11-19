class Review < ApplicationRecord
  # Associations
  belongs_to :reviewable, polymorphic: true

  # Validations
  validates :rating, presence: true, inclusion: { in: 1..5 }
  validates :reviewer_name, presence: true, length: { minimum: 2, maximum: 50 }
  validates :comment, length: { maximum: 500 }, allow_blank: true
end