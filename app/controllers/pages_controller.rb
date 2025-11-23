class PagesController < ApplicationController
  
  def home
      @rooms = Room.where(active: true).limit(6)
  end
  
  def search
    
    if params[:search].present? && params[:search].strip != ""
      session[:loc_search] = params[:search]
    end

   

  if session[:loc_search].present?
    @rooms = Room.all
    @rooms = @rooms.where("address LIKE ?", "%#{session[:loc_search]}%")
  end

  @arrRooms = @rooms.to_a
end
end

