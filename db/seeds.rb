# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
require 'net/http'
require 'json'
require 'faker'

# Clear existing data
puts "Clearing existing data..."
RecipeIngredient.destroy_all
Review.destroy_all
Recipe.destroy_all
Restaurant.destroy_all
Ingredient.destroy_all
CuisineType.destroy_all

puts "Starting seed process..."

# ========================================
# DATA SOURCE 1: Create Cuisine Types (Manual)
# ========================================
puts "\n1. Creating Cuisine Types..."
cuisine_types = [
  'Italian', 'Mexican', 'Chinese', 'Japanese', 'Indian',
  'Thai', 'French', 'American', 'Mediterranean', 'Korean'
]

cuisine_objects = {}
cuisine_types.each do |name|
  cuisine = CuisineType.create!(name: name)
  cuisine_objects[name] = cuisine
  puts "  Created: #{name}"
end

# ========================================
# DATA SOURCE 2: Spoonacular API (Recipes)
# ========================================
puts "\n2. Fetching recipes from Spoonacular API..."

# TODO: Replace with your actual API key
API_KEY = 'YOUR_SPOONACULAR_API_KEY_HERE'
# Get free key at: https://spoonacular.com/food-api

# Map API cuisine types to our cuisine types
cuisine_mapping = {
  'Italian' => cuisine_objects['Italian'],
  'Mexican' => cuisine_objects['Mexican'],
  'Chinese' => cuisine_objects['Chinese'],
  'Japanese' => cuisine_objects['Japanese'],
  'Indian' => cuisine_objects['Indian'],
  'Thai' => cuisine_objects['Thai'],
  'French' => cuisine_objects['French'],
  'American' => cuisine_objects['American'],
  'Mediterranean' => cuisine_objects['Mediterranean'],
  'Korean' => cuisine_objects['Korean']
}

recipe_count = 0
cuisine_mapping.each do |cuisine_name, cuisine_obj|
  begin
    # Fetch 10 recipes per cuisine
    uri = URI("https://api.spoonacular.com/recipes/complexSearch?apiKey=#{API_KEY}&cuisine=#{cuisine_name}&number=10&addRecipeInformation=true")
    response = Net::HTTP.get(uri)
    data = JSON.parse(response)

    if data['results']
      data['results'].each do |recipe_data|
        recipe = Recipe.create!(
          api_id: recipe_data['id'],
          title: recipe_data['title'],
          ready_in_minutes: recipe_data['readyInMinutes'],
          servings: recipe_data['servings'],
          image_url: recipe_data['image'],
          summary: recipe_data['summary'] || "Delicious #{cuisine_name} recipe",
          instructions: "Check the recipe online for detailed instructions.",
          cuisine_type: cuisine_obj
        )

        # Add ingredients if available
        if recipe_data['extendedIngredients']
          recipe_data['extendedIngredients'].first(5).each do |ing_data|
            ingredient = Ingredient.find_or_create_by!(name: ing_data['name'].downcase)
            RecipeIngredient.create!(
              recipe: recipe,
              ingredient: ingredient,
              amount: ing_data['amount'].to_s,
              unit: ing_data['unit'] || 'unit'
            )
          end
        end

        recipe_count += 1
        puts "  Created recipe: #{recipe.title}"
      end
    end

    # Respect API rate limits
    sleep(1)
  rescue => e
    puts "  Error fetching #{cuisine_name} recipes: #{e.message}"
  end
end

puts "  Total recipes created: #{recipe_count}"

# ========================================
# DATA SOURCE 3: Restaurant Data (Faker)
# ========================================
puts "\n3. Generating restaurants using Faker..."

cities = ['New York', 'Los Angeles', 'Chicago', 'Houston', 'Phoenix',
          'San Francisco', 'Seattle', 'Boston', 'Miami', 'Denver']
states = ['NY', 'CA', 'IL', 'TX', 'AZ', 'CA', 'WA', 'MA', 'FL', 'CO']

50.times do |i|
  city_index = i % cities.length

  restaurant = Restaurant.create!(
    name: Faker::Restaurant.name,
    address: Faker::Address.street_address,
    city: cities[city_index],
    state: states[city_index],
    zip_code: Faker::Address.zip_code,
    phone: "#{rand(200..999)}-#{rand(200..999)}-#{rand(1000..9999)}",
    latitude: Faker::Address.latitude,
    longitude: Faker::Address.longitude,
    cuisine_type: cuisine_objects.values.sample
  )

  puts "  Created restaurant: #{restaurant.name}"
end

# ========================================
# Generate Reviews for Recipes and Restaurants (Faker)
# ========================================
puts "\n4. Generating reviews using Faker..."

review_count = 0

# Add reviews to recipes
Recipe.all.each do |recipe|
  rand(1..4).times do
    Review.create!(
      reviewable: recipe,
      rating: rand(3..5),
      reviewer_name: Faker::Name.name,
      comment: Faker::Restaurant.review
    )
    review_count += 1
  end
end

# Add reviews to restaurants
Restaurant.all.each do |restaurant|
  rand(1..4).times do
    Review.create!(
      reviewable: restaurant,
      rating: rand(3..5),
      reviewer_name: Faker::Name.name,
      comment: Faker::Restaurant.review
    )
    review_count += 1
  end
end

puts "  Total reviews created: #{review_count}"

# ========================================
# Summary
# ========================================
puts "\n" + "="*50
puts "SEED COMPLETE!"
puts "="*50
puts "Cuisine Types: #{CuisineType.count}"
puts "Recipes: #{Recipe.count}"
puts "Restaurants: #{Restaurant.count}"
puts "Ingredients: #{Ingredient.count}"
puts "Recipe-Ingredients: #{RecipeIngredient.count}"
puts "Reviews: #{Review.count}"
puts "TOTAL ROWS: #{CuisineType.count + Recipe.count + Restaurant.count + Ingredient.count + RecipeIngredient.count + Review.count}"
puts "="*50