# Development Guide

Guide for developers extending and maintaining the Pipedrive API Demo application.

## Project Structure

```
pipedrive-api-demo/
├── app/
│   ├── controllers/          # Request handlers
│   │   ├── application_controller.rb
│   │   ├── dashboard_controller.rb
│   │   ├── deals_controller.rb
│   │   ├── people_controller.rb
│   │   ├── organizations_controller.rb
│   │   ├── search_controller.rb
│   │   └── configuration_controller.rb
│   ├── services/             # Business logic
│   │   └── pipedrive_service.rb
│   ├── helpers/              # View helpers
│   │   └── application_helper.rb
│   ├── models/               # Active Record models (if needed)
│   └── views/                # HTML/ERB templates
│       ├── layouts/
│       ├── shared/
│       ├── dashboard/
│       ├── deals/
│       ├── people/
│       ├── organizations/
│       ├── search/
│       └── configuration/
├── config/
│   ├── application.rb        # App configuration
│   ├── routes.rb             # URL routing
│   ├── boot.rb               # Bundler setup
│   ├── database.yml          # Database config
│   └── environments/         # Environment-specific configs
├── db/
│   ├── migrate/              # Database migrations
│   └── schema.rb             # Current schema
├── public/
│   └── assets/               # Static assets
├── log/                      # Log files
├── tmp/                      # Temporary files
├── Gemfile                   # Ruby dependencies
├── Gemfile.lock              # Locked dependency versions
├── README.md                 # Project overview
├── CONFIGURATION.md          # Configuration guide
├── FEATURES.md               # Feature documentation
├── DEPLOYMENT.md             # Deployment guide
└── DEVELOPMENT.md            # This file
```

## Setup for Development

### 1. Clone Repository

```bash
git clone git@github.com:loadout-ca/pipedrive-api-demo.git
cd pipedrive-api-demo
```

### 2. Install Dependencies

```bash
bundle install
```

### 3. Configure Environment

Create `.env.local`:

```bash
cp .env.example .env.local
```

Edit `.env.local` with your Pipedrive credentials:

```bash
PIPEDRIVE_API_TOKEN=your_token
PIPEDRIVE_COMPANY_DOMAIN=your_domain
RAILS_ENV=development
```

### 4. Setup Database

```bash
rails db:create
rails db:migrate
```

### 5. Start Development Server

```bash
rails server
```

Visit: http://localhost:3000

## Development Workflow

### Adding a New Feature

#### 1. Create Route

Edit `config/routes.rb`:

```ruby
resources :new_resource, only: [:index, :show, :new, :create]
```

#### 2. Create Controller

Create `app/controllers/new_resources_controller.rb`:

```ruby
class NewResourcesController < ApplicationController
  before_action :require_configuration
  
  def index
    @items = pipedrive_service.get_new_resources
  end
  
  def show
    @item = pipedrive_service.get_new_resource(params[:id])
  end
  
  def new
    @item = {}
  end
  
  def create
    result = pipedrive_service.create_new_resource(params)
    
    if result[:success]
      redirect_to new_resources_path, notice: "Created successfully"
    else
      flash.now[:alert] = result[:error]
      render :new
    end
  end
end
```

#### 3. Add Service Methods

Edit `app/services/pipedrive_service.rb`:

```ruby
def get_new_resources(limit: 50, start: 0)
  return [] unless configured?
  
  response = api_request("new_resource", {
    limit: limit,
    start: start,
    api_token: @api_token
  })
  
  response["success"] ? response["data"] || [] : []
end

def create_new_resource(params)
  return { success: false, error: "Not configured" } unless configured?
  
  resource_params = {
    name: params[:name],
    value: params[:value],
    api_token: @api_token
  }.compact
  
  response = api_request("new_resource", resource_params, method: :post)
  
  if response["success"]
    { success: true, data: response["data"] }
  else
    { success: false, error: response["error"] }
  end
end
```

#### 4. Create Views

Create `app/views/new_resources/index.html.erb`:

```erb
<h1>New Resources</h1>

<%= link_to "+ New", new_new_resource_path, class: "btn btn-primary" %>

<% if @items.any? %>
  <table>
    <tr>
      <th>Name</th>
      <th>Value</th>
      <th>Actions</th>
    </tr>
    <% @items.each do |item| %>
      <tr>
        <td><%= item["name"] %></td>
        <td><%= item["value"] %></td>
        <td><%= link_to "View", new_resource_path(item["id"]) %></td>
      </tr>
    <% end %>
  </table>
<% end %>
```

#### 5. Add Navigation Link

Edit `app/views/shared/_navbar.html.erb`:

```erb
<%= link_to "New Resources", new_resources_path %>
```

### Adding a New Gem

1. Add to `Gemfile`:
   ```ruby
   gem "new_gem", "~> 1.0"
   ```

2. Install:
   ```bash
   bundle install
   ```

3. Commit:
   ```bash
   git add Gemfile Gemfile.lock
   git commit -m "Add new_gem for [feature]"
   ```

### Making Database Changes

1. Create migration:
   ```bash
   rails generate migration AddFieldToTable field:type
   ```

2. Edit migration in `db/migrate/`:
   ```ruby
   class AddFieldToTable < ActiveRecord::Migration[8.0]
     def change
       add_column :table_name, :field, :type
       add_index :table_name, :field
     end
   end
   ```

3. Run migration:
   ```bash
   rails db:migrate
   ```

4. Commit:
   ```bash
   git add db/
   git commit -m "Add field to table"
   ```

## Code Style & Standards

### Rails Conventions

Follow Rails conventions for directory structure:

- **Models**: `app/models/model_name.rb`
- **Controllers**: `app/controllers/resources_controller.rb`
- **Views**: `app/views/resources/action.html.erb`
- **Services**: `app/services/service_name.rb`
- **Helpers**: `app/helpers/resources_helper.rb`

### Ruby Style

Follow Ruby style guide:

```ruby
# Use 2 spaces for indentation
class MyClass
  def my_method
    # Code here
  end
end

# Use meaningful variable names
user_emails = users.map(&:email)

# Use early returns
return nil unless configured?

# String interpolation
name = "World"
puts "Hello, #{name}!"
```

### Rails Best Practices

```ruby
# Use before_action for common setup
before_action :require_configuration, only: [:index, :show]

# Use private for internal methods
private

def require_configuration
  redirect_to configuration_path unless configured?
end

# Use helper methods in views
def format_currency(amount)
  "#{currency} #{number_to_currency(amount)}"
end

# Use namespaced routes for admin
namespace :admin do
  resources :users
end
```

## Testing

### Run Tests

```bash
rails test
```

### Test File Locations

- **Controller tests**: `test/controllers/`
- **Model tests**: `test/models/`
- **Helper tests**: `test/helpers/`
- **Integration tests**: `test/integration/`

### Writing Tests

Example controller test:

```ruby
# test/controllers/deals_controller_test.rb
require "test_helper"

class DealsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @deal = deals(:one)
  end

  test "should get index" do
    get deals_url
    assert_response :success
  end

  test "should create deal" do
    assert_difference('Deal.count') do
      post deals_url, params: { deal: { title: "New Deal" } }
    end
    assert_redirected_to deal_url(Deal.last)
  end
end
```

## Debugging

### Rails Console

```bash
rails console

# Test service
service = PipedriveService.new
service.get_deals

# Check model
Deal.all
Deal.find(1)
```

### Debugging Requests

Add `byebug` in controller:

```ruby
def index
  byebug
  @deals = pipedrive_service.get_deals
end
```

Then in console:
```
(byebug) @deals
(byebug) continue
```

### Check Logs

```bash
tail -f log/development.log
```

## API Integration

### Adding New Endpoint

In `PipedriveService`:

```ruby
def new_endpoint(params = {})
  return nil unless configured?
  
  response = api_request("endpoint", params.merge(api_token: @api_token))
  response["success"] ? response["data"] : nil
rescue StandardError => e
  Rails.logger.error("Error: #{e.message}")
  nil
end
```

### Handling API Errors

```ruby
def create_resource(params)
  begin
    response = api_request("endpoint", params, method: :post)
    
    if response["success"]
      { success: true, data: response["data"] }
    else
      { success: false, error: response["error"] || "Unknown error" }
    end
  rescue Timeout::Error
    { success: false, error: "Request timeout" }
  rescue StandardError => e
    Rails.logger.error("API Error: #{e.message}")
    { success: false, error: "An error occurred" }
  end
end
```

## Version Control

### Commit Messages

Use clear, descriptive commit messages:

```bash
# Feature
git commit -m "Add deal search functionality"

# Bug fix
git commit -m "Fix: Prevent nil value error in deals list"

# Refactor
git commit -m "Refactor: Extract deal formatting to helper"

# Documentation
git commit -m "Docs: Add deployment instructions"

# Dependency update
git commit -m "Deps: Update rails to 8.0.1"
```

### Branching Strategy

```bash
# Create feature branch
git checkout -b feature/new-feature

# Make changes and commit
git commit -m "Add new feature"

# Push to GitHub
git push origin feature/new-feature

# Create pull request on GitHub
# After approval, merge and delete branch
```

### Pull Request Template

```markdown
## Description
Brief description of changes

## Changes
- Change 1
- Change 2
- Change 3

## Testing
How to test the changes

## Screenshots
If applicable

## Checklist
- [ ] Code follows style guide
- [ ] All tests pass
- [ ] Documentation updated
- [ ] No breaking changes
```

## Performance Optimization

### Caching

```ruby
# Cache deal list
cached_deals = Rails.cache.fetch("deals_list", expires_in: 1.hour) do
  pipedrive_service.get_deals
end

# Cache bust on update
Rails.cache.delete("deals_list")
```

### Database Queries

```ruby
# Use includes to prevent N+1 queries
Deal.includes(:person, :organization).all

# Add indexes for frequently filtered fields
add_index :deals, :status
add_index :deals, :person_id
```

### Asset Optimization

```bash
# Precompile assets
rails assets:precompile

# Check asset size
ls -lah public/assets/
```

## Security

### Secure Credentials

Never commit credentials to Git:

```bash
# Use .env.local (in .gitignore)
PIPEDRIVE_API_TOKEN=secret

# Or Rails encrypted credentials
rails credentials:edit
```

### Input Validation

```ruby
# Validate user input
def create
  params.require(:deal).permit(:title, :value)
  
  @deal = Deal.new(deal_params)
end

def deal_params
  params.require(:deal).permit(:title, :value, :status)
end
```

### SQL Injection Prevention

Rails ORM prevents SQL injection:

```ruby
# Safe
Deal.where("status = ?", user_input)

# NOT safe
Deal.where("status = #{user_input}")  # Don't do this!
```

## Useful Commands

### Rails Commands

```bash
# Generate scaffold
rails generate scaffold Deal title value:decimal

# Create migration
rails generate migration AddStatusToDeals status:string

# Run migrations
rails db:migrate

# Reset database
rails db:drop db:create db:migrate

# Start server
rails server -b 0.0.0.0

# Rails console
rails console

# Check routes
rails routes
```

### Git Commands

```bash
# View commit history
git log --oneline

# See changes
git diff

# Stage changes
git add file.rb

# Commit
git commit -m "message"

# Push
git push origin branch-name

# Pull
git pull origin main
```

### Bundler Commands

```bash
# Install gems
bundle install

# Update gems
bundle update

# Check for outdated gems
bundle outdated

# Check security issues
bundle audit
```

## Environment Variables

### Development

Create `.env.local`:

```bash
RAILS_ENV=development
PIPEDRIVE_API_TOKEN=dev_token
PIPEDRIVE_COMPANY_DOMAIN=dev_domain
```

### Production

Set on server:

```bash
export RAILS_ENV=production
export PIPEDRIVE_API_TOKEN=prod_token
export PIPEDRIVE_COMPANY_DOMAIN=prod_domain
export SECRET_KEY_BASE=$(rails secret)
```

## Troubleshooting

### Bundle Issues

```bash
# Update Gemfile.lock
bundle update

# Check for dependency conflicts
bundle check
```

### Database Issues

```bash
# Reset database
rails db:drop db:create db:migrate

# View schema
rails db:schema:dump
```

### Server Issues

```bash
# Check port in use
lsof -i :3000

# Kill process
kill -9 PID

# Clear temp files
rails tmp:clear
```

### API Issues

```bash
# Check API token
echo $PIPEDRIVE_API_TOKEN

# Test API connection
curl -X GET "https://api.pipedrive.com/v1/users/me?api_token=$PIPEDRIVE_API_TOKEN"
```

## Resources

- [Rails Guides](https://guides.rubyonrails.org)
- [Ruby Documentation](https://ruby-doc.org)
- [Pipedrive API Docs](https://developers.pipedrive.com)
- [HTTParty Documentation](https://github.com/jnunemaker/httparty)
- [Tailwind CSS](https://tailwindcss.com)

## Contributing

1. Create feature branch
2. Make changes with clear commits
3. Write/update tests
4. Update documentation
5. Create pull request
6. Respond to code review
7. Merge when approved

## Questions?

Check these files first:
- README.md - Project overview
- CONFIGURATION.md - Setup help
- FEATURES.md - Feature documentation
- DEPLOYMENT.md - Deployment help

Then check the code comments and Rails documentation.
