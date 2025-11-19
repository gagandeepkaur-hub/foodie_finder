class RestaurantsController < ApplicationController
  def index
    @restaurants = Restaurant.includes(:cuisine_type).page(params[:page]).per(12)
    @cuisine_types = CuisineType.all
  end

  def show
    @restaurant = Restaurant.includes(:cuisine_type, :reviews).find(params[:id])
  end
end