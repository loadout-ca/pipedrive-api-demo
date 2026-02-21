class SearchController < ApplicationController
  before_action :require_configuration
  
  def index
    @query = params[:q]&.strip
    
    if @query.present?
      @deals = pipedrive_service.search_deals(@query)
      @people = pipedrive_service.search_people(@query)
      @organizations = pipedrive_service.search_organizations(@query)
    else
      @deals = []
      @people = []
      @organizations = []
    end
  end
  
  def deals
    @query = params[:q]&.strip
    @deals = @query.present? ? pipedrive_service.search_deals(@query) : []
    render :index
  end
  
  def people
    @query = params[:q]&.strip
    @people = @query.present? ? pipedrive_service.search_people(@query) : []
    render :index
  end
  
  def organizations
    @query = params[:q]&.strip
    @organizations = @query.present? ? pipedrive_service.search_organizations(@query) : []
    render :index
  end
end
