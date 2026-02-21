class ApplicationController < ActionController::Base
  before_action :initialize_pipedrive_service
  
  helper_method :pipedrive_service, :configured?
  
  protected
  
  def initialize_pipedrive_service
    @pipedrive_service = PipedriveService.new
  end
  
  def pipedrive_service
    @pipedrive_service
  end
  
  def configured?
    pipedrive_service.configured?
  end
  
  def require_configuration
    unless configured?
      redirect_to configuration_path, alert: "Please configure Pipedrive API credentials first."
    end
  end
end
