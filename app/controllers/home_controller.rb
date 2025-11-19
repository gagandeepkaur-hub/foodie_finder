class HomeController < ApplicationController
  def index
    @featured_recipes = Recipe.limit(6)
    @featured_restaurants = Restaurant.limit(6)
    @cuisine_types = CuisineType.all
  end

  def search
    @query = params[:query]
    @cuisine_filter = params[:cuisine_type_id]

    # Start with all recipes and restaurants
    @recipes = Recipe.all
    @restaurants = Restaurant.all

    # Apply text search if query present
    if @query.present?
      @recipes = @recipes.search(@query)
      @restaurants = @restaurants.search(@query)
    end

    # Apply cuisine filter if selected
    if @cuisine_filter.present?
      @recipes = @recipes.by_cuisine(@cuisine_filter)
      @restaurants = @restaurants.by_cuisine(@cuisine_filter)
    end

    @cuisine_types = CuisineType.all
  end
end