class ConfigurationController < ApplicationController
  def index
    @api_token = ENV["PIPEDRIVE_API_TOKEN"]
    @company_domain = ENV["PIPEDRIVE_COMPANY_DOMAIN"]
    @api_base_url = ENV["PIPEDRIVE_API_BASE_URL"] || "https://api.pipedrive.com/v1"
  end
  
  def update
    # In a production app, you'd store these in encrypted credentials or a database
    # For this demo, we're showing the pattern with environment variables
    
    api_token = params[:api_token]&.strip
    company_domain = params[:company_domain]&.strip
    
    if api_token.present? && company_domain.present?
      # Update the Pipedrive service with new credentials
      pipedrive_service.update_credentials(api_token, company_domain)
      
      # In production, you'd save these securely
      # For demo purposes, we'll just show a success message
      redirect_to configuration_path, notice: "Configuration updated successfully. Please restart the application to apply changes."
    else
      redirect_to configuration_path, alert: "API token and company domain are required."
    end
  end
end
