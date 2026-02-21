class OrganizationsController < ApplicationController
  before_action :require_configuration
  
  def index
    @organizations = pipedrive_service.get_organizations(limit: 50)
  end
  
  def show
    @organization = pipedrive_service.get_organization(params[:id])
    
    unless @organization
      redirect_to organizations_path, alert: "Organization not found."
    end
  end
end
