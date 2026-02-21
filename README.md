# Pipedrive API Demo Application

A modern Rails 8 application demonstrating the capabilities of the `pipedrive-api` gem. This demo app showcases how to integrate Pipedrive's API into a Ruby on Rails application with a clean, user-friendly interface.

## 🎯 Features

### Core Functionality

- **Dashboard** - Overview of your Pipedrive data with quick stats
- **Deals Management** - View, create, and manage deals
- **People/Contacts** - Manage your contacts and CRM relationships
- **Organizations** - Browse organizations in your Pipedrive account
- **Search** - Unified search across deals, people, and organizations
- **Configuration** - Easy setup for API credentials

### Technical Features

- Built with **Rails 8** - Latest Rails framework
- **Tailwind CSS** - Modern, responsive UI
- **PipedriveService** - Clean service layer wrapping the gem
- **RESTful Architecture** - Standard Rails REST patterns
- **Production-Ready** - Deployable to production environments
- **Well-Documented Code** - Clear examples of gem usage

## 📋 Requirements

- Ruby 3.3.0 or higher
- Rails 8.0.0 or higher
- SQLite3
- Pipedrive account with API access

## 🚀 Getting Started

### 1. Clone the Repository

```bash
git clone git@github.com:loadout-ca/pipedrive-api-demo.git
cd pipedrive-api-demo
```

### 2. Install Dependencies

```bash
bundle install
```

### 3. Setup the Database

```bash
rails db:create
rails db:migrate
```

### 4. Configure Pipedrive Credentials

You have two options:

**Option A: Using the Web Interface**

1. Start the Rails server: `rails s`
2. Navigate to `http://localhost:3000/configuration`
3. Enter your API token and company domain
4. Click "Save Configuration"

**Option B: Using Environment Variables**

```bash
export PIPEDRIVE_API_TOKEN="your_api_token_here"
export PIPEDRIVE_COMPANY_DOMAIN="your_company_domain"
export PIPEDRIVE_API_BASE_URL="https://api.pipedrive.com/v1"  # Optional
```

### 5. Start the Server

```bash
rails server
# Or with more verbose output:
rails server -b 0.0.0.0
```

Visit `http://localhost:3000` in your browser.

## 🔧 Configuration

### Getting Your Pipedrive API Credentials

1. Log in to your Pipedrive account
2. Go to **Settings** → **Personal Preferences** → **API**
3. Copy your **API token**
4. Your company domain is the subdomain from your Pipedrive URL
   - Example: If your URL is `mycompany.pipedrive.com`, your domain is `mycompany`

### Environment Variables

The application supports the following environment variables:

```bash
PIPEDRIVE_API_TOKEN          # Your Pipedrive API token (required)
PIPEDRIVE_COMPANY_DOMAIN     # Your company domain (required)
PIPEDRIVE_API_BASE_URL       # API endpoint (default: https://api.pipedrive.com/v1)
```

## 📚 Project Structure

```
pipedrive-api-demo/
├── app/
│   ├── controllers/
│   │   ├── application_controller.rb    # Base controller with Pipedrive setup
│   │   ├── dashboard_controller.rb      # Dashboard with overview
│   │   ├── deals_controller.rb          # Deals CRUD operations
│   │   ├── people_controller.rb         # People/contacts CRUD
│   │   ├── organizations_controller.rb  # Organizations listing
│   │   ├── search_controller.rb         # Search functionality
│   │   └── configuration_controller.rb  # API credential configuration
│   ├── services/
│   │   └── pipedrive_service.rb         # Wrapper around pipedrive-api gem
│   ├── helpers/
│   │   └── application_helper.rb        # Utility helpers
│   └── views/
│       ├── layouts/
│       │   └── application.html.erb     # Main layout
│       ├── shared/
│       │   ├── _navbar.html.erb         # Navigation bar
│       │   ├── _alerts.html.erb         # Alert messages
│       │   └── _footer.html.erb         # Footer
│       ├── dashboard/
│       ├── deals/
│       ├── people/
│       ├── organizations/
│       ├── search/
│       └── configuration/
├── config/
│   ├── routes.rb                        # Application routes
│   ├── application.rb                   # Application configuration
│   └── database.yml                     # Database configuration
├── db/
│   └── migrate/                         # Database migrations
├── Gemfile                              # Ruby dependencies
├── README.md                            # This file
└── CONFIGURATION.md                     # Detailed configuration guide
```

## 🛠️ Architecture

### PipedriveService

The `PipedriveService` class provides a clean interface to the pipedrive-api gem:

```ruby
# Initialize the service
service = PipedriveService.new(api_token, company_domain)

# Check if configured
if service.configured?
  # Fetch deals
  deals = service.get_deals(limit: 50)
  
  # Fetch people
  people = service.get_people(limit: 50)
  
  # Search
  results = service.search_deals("Enterprise")
  
  # Create
  result = service.create_deal({
    title: "New Deal",
    value: 10000,
    currency: "USD",
    status: "open"
  })
end
```

### Controllers

Controllers inherit from `ApplicationController` which initializes the Pipedrive service:

```ruby
class DealsController < ApplicationController
  before_action :require_configuration  # Ensure API is configured
  
  def index
    @deals = pipedrive_service.get_deals(limit: 50)
  end
end
```

## 🎨 UI Components

### Tailwind CSS Styling

The application uses Tailwind CSS for modern, responsive design:

- **Dashboard Cards** - Summary statistics
- **Data Tables** - Responsive tables with hover states
- **Forms** - Clean, accessible form inputs
- **Alerts** - Success, warning, and error messages
- **Navigation** - Responsive navbar with search

## 📖 Usage Examples

### Fetching Deals

```erb
<% deals = pipedrive_service.get_deals(limit: 50) %>
<% deals.each do |deal| %>
  <h2><%= deal["title"] %></h2>
  <p>Value: $<%= deal["value"] %></p>
  <p>Status: <%= deal["status"] %></p>
<% end %>
```

### Creating a Deal

```ruby
result = pipedrive_service.create_deal({
  title: "Enterprise Contract",
  value: 50000,
  currency: "USD",
  person_id: 123,
  org_id: 456,
  status: "open"
})

if result[:success]
  @deal = result[:data]
else
  @error = result[:error]
end
```

### Searching

```ruby
# Search deals
deals = pipedrive_service.search_deals("cloud")

# Search people
people = pipedrive_service.search_people("john")

# Search organizations
orgs = pipedrive_service.search_organizations("tech")
```

## 🚀 Deployment

### Production Build

The application is ready for production deployment. Follow these steps:

1. **Set up environment variables** on your production server
2. **Install dependencies**: `bundle install --production`
3. **Compile assets**: `rails assets:precompile`
4. **Migrate database**: `rails db:migrate`
5. **Start the server**: `rails s -e production`

### Kamal Deployment

The app includes Kamal configuration for containerized deployment. See `config/deploy.yml`.

### Heroku

Deploy to Heroku with a single command:

```bash
heroku create
git push heroku main
heroku run rails db:migrate
```

## 🧪 Testing

Run the test suite:

```bash
rails test
```

Run specific tests:

```bash
rails test test/controllers/deals_controller_test.rb
```

## 📝 API Reference

### PipedriveService Methods

#### Deals

- `get_deals(limit: 50, start: 0)` - Fetch deals
- `get_deal(deal_id)` - Fetch single deal
- `create_deal(params)` - Create new deal
- `search_deals(term)` - Search deals

#### People

- `get_people(limit: 50, start: 0)` - Fetch people
- `get_person(person_id)` - Fetch single person
- `create_person(params)` - Create new person
- `search_people(term)` - Search people

#### Organizations

- `get_organizations(limit: 50, start: 0)` - Fetch organizations
- `get_organization(org_id)` - Fetch single organization
- `search_organizations(term)` - Search organizations

#### Utilities

- `configured?` - Check if API credentials are set
- `update_credentials(token, domain)` - Update API credentials

## 🔐 Security

- API credentials are not stored in the application
- Use environment variables for sensitive data
- The demo includes password field obfuscation in the UI
- Always use HTTPS in production
- Implement proper authentication/authorization for your app

## 🐛 Troubleshooting

### "Not Configured" Error

The application requires Pipedrive API credentials. Visit `/configuration` to set them up.

### API Token Invalid

Double-check your API token from Pipedrive Settings → Personal Preferences → API.

### Company Domain Issues

Ensure you're using just the subdomain. If your URL is `acme.pipedrive.com`, use `acme` as the domain.

### Database Errors

Reset the database:

```bash
rails db:drop db:create db:migrate
```

## 📚 Additional Resources

- [Pipedrive API Documentation](https://developers.pipedrive.com)
- [pipedrive-api Gem](https://github.com/loadout-ca/pipedrive-api)
- [Rails 8 Guide](https://guides.rubyonrails.org)
- [Tailwind CSS](https://tailwindcss.com)

## 🤝 Contributing

This is a demo application. Contributions are welcome! Please feel free to submit issues and pull requests.

## 📄 License

MIT License - See LICENSE file for details.

## 👥 Author

Built by [Loadout](https://loadout.ca) as a demonstration of the pipedrive-api gem capabilities.

## 🎓 Learning Resources

This demo app is designed to help developers understand:

1. How to integrate third-party APIs in Rails
2. Service layer architecture patterns
3. RESTful API design in Rails
4. Working with external API responses
5. Building production-ready Rails applications
6. Tailwind CSS for modern UI design

## 📞 Support

For issues with the gem, visit: https://github.com/loadout-ca/pipedrive-api

For Pipedrive API support: https://support.pipedrive.com
