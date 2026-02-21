class PipedriveService
  # Wrapper service for the pipedrive-api gem
  # Provides a clean interface to interact with Pipedrive API
  
  attr_reader :client
  
  def initialize(api_token = nil, company_domain = nil)
    @api_token = api_token || Rails.configuration.pipedrive[:api_token]
    @company_domain = company_domain || Rails.configuration.pipedrive[:company_domain]
    @base_url = Rails.configuration.pipedrive[:api_base_url]
    
    initialize_client
  end
  
  # Configuration validation
  def configured?
    @api_token.present? && @company_domain.present?
  end
  
  # ========== DEALS ==========
  
  def get_deals(limit: 50, start: 0)
    return [] unless configured?
    
    response = api_request("deals", {
      limit: limit,
      start: start,
      api_token: @api_token
    })
    
    response["success"] ? response["data"] || [] : []
  rescue StandardError => e
    Rails.logger.error("Error fetching deals: #{e.message}")
    []
  end
  
  def get_deal(deal_id)
    return nil unless configured?
    
    response = api_request("deals/#{deal_id}", { api_token: @api_token })
    response["success"] ? response["data"] : nil
  rescue StandardError => e
    Rails.logger.error("Error fetching deal #{deal_id}: #{e.message}")
    nil
  end
  
  def create_deal(params)
    return { success: false, error: "Not configured" } unless configured?
    
    deal_params = {
      title: params[:title],
      person_id: params[:person_id],
      org_id: params[:org_id],
      value: params[:value],
      currency: params[:currency] || "USD",
      status: params[:status] || "open",
      api_token: @api_token
    }.compact
    
    response = api_request("deals", deal_params, method: :post)
    
    if response["success"]
      { success: true, data: response["data"] }
    else
      { success: false, error: response["error"] || "Failed to create deal" }
    end
  rescue StandardError => e
    Rails.logger.error("Error creating deal: #{e.message}")
    { success: false, error: e.message }
  end
  
  def search_deals(term)
    return [] unless configured?
    
    response = api_request("deals/search", {
      term: term,
      api_token: @api_token
    })
    
    response["success"] ? response["data"] || [] : []
  rescue StandardError => e
    Rails.logger.error("Error searching deals: #{e.message}")
    []
  end
  
  # ========== PEOPLE ==========
  
  def get_people(limit: 50, start: 0)
    return [] unless configured?
    
    response = api_request("persons", {
      limit: limit,
      start: start,
      api_token: @api_token
    })
    
    response["success"] ? response["data"] || [] : []
  rescue StandardError => e
    Rails.logger.error("Error fetching people: #{e.message}")
    []
  end
  
  def get_person(person_id)
    return nil unless configured?
    
    response = api_request("persons/#{person_id}", { api_token: @api_token })
    response["success"] ? response["data"] : nil
  rescue StandardError => e
    Rails.logger.error("Error fetching person #{person_id}: #{e.message}")
    nil
  end
  
  def create_person(params)
    return { success: false, error: "Not configured" } unless configured?
    
    person_params = {
      name: params[:name],
      email: params[:email],
      phone: params[:phone],
      org_id: params[:org_id],
      api_token: @api_token
    }.compact
    
    response = api_request("persons", person_params, method: :post)
    
    if response["success"]
      { success: true, data: response["data"] }
    else
      { success: false, error: response["error"] || "Failed to create person" }
    end
  rescue StandardError => e
    Rails.logger.error("Error creating person: #{e.message}")
    { success: false, error: e.message }
  end
  
  def search_people(term)
    return [] unless configured?
    
    response = api_request("persons/search", {
      term: term,
      api_token: @api_token
    })
    
    response["success"] ? response["data"] || [] : []
  rescue StandardError => e
    Rails.logger.error("Error searching people: #{e.message}")
    []
  end
  
  # ========== ORGANIZATIONS ==========
  
  def get_organizations(limit: 50, start: 0)
    return [] unless configured?
    
    response = api_request("organizations", {
      limit: limit,
      start: start,
      api_token: @api_token
    })
    
    response["success"] ? response["data"] || [] : []
  rescue StandardError => e
    Rails.logger.error("Error fetching organizations: #{e.message}")
    []
  end
  
  def get_organization(org_id)
    return nil unless configured?
    
    response = api_request("organizations/#{org_id}", { api_token: @api_token })
    response["success"] ? response["data"] : nil
  rescue StandardError => e
    Rails.logger.error("Error fetching organization #{org_id}: #{e.message}")
    nil
  end
  
  def search_organizations(term)
    return [] unless configured?
    
    response = api_request("organizations/search", {
      term: term,
      api_token: @api_token
    })
    
    response["success"] ? response["data"] || [] : []
  rescue StandardError => e
    Rails.logger.error("Error searching organizations: #{e.message}")
    []
  end
  
  # ========== UTILITIES ==========
  
  def update_credentials(api_token, company_domain)
    @api_token = api_token
    @company_domain = company_domain
    initialize_client
  end
  
  private
  
  def initialize_client
    # Initialize the pipedrive-api gem client if needed
    # This is a placeholder for future integration with the actual gem
  end
  
  def api_request(endpoint, params = {}, method: :get)
    url = "#{@base_url}/#{endpoint}"
    
    case method
    when :get
      response = HTTParty.get(url, query: params)
    when :post
      response = HTTParty.post(url, body: params.to_json, headers: { 'Content-Type' => 'application/json' })
    else
      raise "Unsupported HTTP method: #{method}"
    end
    
    if response.is_a?(Hash)
      response
    else
      JSON.parse(response.body)
    end
  end
end
