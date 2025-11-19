class RecipesController < ApplicationController
  def index
    @recipes = Recipe.includes(:cuisine_type).page(params[:page]).per(12)
    @cuisine_types = CuisineType.all
  end

  def show
    @recipe = Recipe.includes(:cuisine_type, :ingredients, :reviews).find(params[:id])
  end
end