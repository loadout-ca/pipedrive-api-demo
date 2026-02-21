class DashboardController < ApplicationController
  def index
    if configured?
      @deals = pipedrive_service.get_deals(limit: 10)
      @people = pipedrive_service.get_people(limit: 10)
      @organizations = pipedrive_service.get_organizations(limit: 10)
      
      @total_deals = @deals.count
      @total_people = @people.count
      @total_organizations = @organizations.count
    else
      @deals = []
      @people = []
      @organizations = []
    end
  end
end
