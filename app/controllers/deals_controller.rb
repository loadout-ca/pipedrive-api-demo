class DealsController < ApplicationController
  before_action :require_configuration, except: [:index]
  
  def index
    if configured?
      @deals = pipedrive_service.get_deals(limit: 50)
    else
      @deals = []
      flash.now[:warning] = "Pipedrive is not configured. Please configure it first."
    end
  end
  
  def show
    @deal = pipedrive_service.get_deal(params[:id])
    
    unless @deal
      redirect_to deals_path, alert: "Deal not found."
    end
  end
  
  def new
    @deal = {}
    @people = pipedrive_service.get_people(limit: 100)
    @organizations = pipedrive_service.get_organizations(limit: 100)
  end
  
  def create
    result = pipedrive_service.create_deal(deal_params)
    
    if result[:success]
      redirect_to deals_path, notice: "Deal created successfully."
    else
      @people = pipedrive_service.get_people(limit: 100)
      @organizations = pipedrive_service.get_organizations(limit: 100)
      flash.now[:alert] = result[:error]
      render :new
    end
  end
  
  private
  
  def deal_params
    params.require(:deal).permit(:title, :person_id, :org_id, :value, :currency, :status)
  end
end
