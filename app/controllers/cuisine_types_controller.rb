class CuisineTypesController < ApplicationController
  def index
    @cuisine_types = CuisineType.all
  end

  def show
    @cuisine_type = CuisineType.find(params[:id])
    @recipes = @cuisine_type.recipes.page(params[:recipes_page]).per(6)
    @restaurants = @cuisine_type.restaurants.page(params[:restaurants_page]).per(6)
  end
end