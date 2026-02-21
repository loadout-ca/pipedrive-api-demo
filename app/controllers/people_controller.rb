class PeopleController < ApplicationController
  before_action :require_configuration, except: [:index]
  
  def index
    if configured?
      @people = pipedrive_service.get_people(limit: 50)
    else
      @people = []
      flash.now[:warning] = "Pipedrive is not configured. Please configure it first."
    end
  end
  
  def show
    @person = pipedrive_service.get_person(params[:id])
    
    unless @person
      redirect_to people_path, alert: "Person not found."
    end
  end
  
  def new
    @person = {}
    @organizations = pipedrive_service.get_organizations(limit: 100)
  end
  
  def create
    result = pipedrive_service.create_person(person_params)
    
    if result[:success]
      redirect_to people_path, notice: "Person created successfully."
    else
      @organizations = pipedrive_service.get_organizations(limit: 100)
      flash.now[:alert] = result[:error]
      render :new
    end
  end
  
  private
  
  def person_params
    params.require(:person).permit(:name, :email, :phone, :org_id)
  end
end
