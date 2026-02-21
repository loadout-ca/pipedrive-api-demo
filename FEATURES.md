# Features & Usage Guide

Complete guide to all features in the Pipedrive API Demo application.

## 🏠 Dashboard

The main dashboard provides an overview of your Pipedrive data.

### What It Shows

- **Quick Statistics**: Total count of deals, people, and organizations
- **Recent Deals**: Latest 5 deals with status and value
- **Recent People**: Latest 5 contacts with email information
- **Navigation Links**: Quick access to all main sections

### Key Features

- Live data from Pipedrive API
- Clean card-based layout
- Status indicators for deals
- Email links for quick contact

### Location

`http://localhost:3000/` or `http://localhost:3000/dashboard`

## 💼 Deals Management

Comprehensive deal management interface integrated with Pipedrive.

### View All Deals

Navigate to **Deals** in the main menu.

**Features:**
- List all deals from Pipedrive
- Sort by status (Open, Won, Lost)
- View deal value and currency
- Click on any deal to view details

### Deal Details View

Click on a deal in the list to see full details.

**Shows:**
- Deal title and ID
- Deal value with currency
- Current status with color coding
- Associated person and organization
- Creation and update timestamps

### Create New Deal

Click **"+ New Deal"** button on the Deals page.

**Form Fields:**
- **Title** (required) - Deal name
- **Value** - Deal amount (optional)
- **Currency** - USD, EUR, GBP, CAD, AUD
- **Person** - Link to contact (optional)
- **Organization** - Link to company (optional)
- **Status** - Open, Won, Lost, Pending

**Example:**
```
Title: Enterprise Annual Contract
Value: 250000
Currency: USD
Person: John Smith
Organization: Acme Corp
Status: Open
```

### Deal Status Colors

- 🔵 **Open** - Active deal in progress
- 🟢 **Won** - Successfully closed
- 🔴 **Lost** - Closed without success
- ⚪ **Pending** - Awaiting action

## 👥 People Management

Manage contacts and relationships in your CRM.

### View All Contacts

Navigate to **People** in the main menu.

**Features:**
- List all contacts from Pipedrive
- View name, email, and phone
- Quick email links for communication
- Click on any person to view details

### Person Details View

Click on a contact to see full information.

**Shows:**
- Contact name and ID
- Email address (clickable mailto link)
- Phone number
- Associated organization
- Account status
- Timestamps

### Add New Person

Click **"+ New Person"** button on the People page.

**Form Fields:**
- **Name** (required) - Contact's full name
- **Email** - Email address (optional)
- **Phone** - Phone number (optional)
- **Organization** - Associated company (optional)

**Example:**
```
Name: Sarah Johnson
Email: sarah@example.com
Phone: +1-555-0123
Organization: Tech Innovations Inc
```

## 🏢 Organizations

View and manage company information.

### View Organizations

Navigate to **Organizations** in the main menu.

**Features:**
- Grid view of all organizations
- Organization name and ID
- Quick access to details
- Hover effects for interactivity

### Organization Details

Click on an organization card to view details.

**Shows:**
- Organization name and ID
- Address and location
- Phone number (clickable)
- Website link
- Country information
- Creation and update timestamps

## 🔍 Search

Unified search across deals, people, and organizations.

### Using Search

1. Use the search bar in the navigation
2. Enter your search term (e.g., "enterprise", "john", "acme")
3. Press Enter or click the search button

### Search Results

Results are organized by type with counts:

**Example:**
```
💼 Deals (3)
- Enterprise Contract
- Q4 Sales Deal
- Expansion Project

👥 People (2)
- John Smith (john@example.com)
- Sarah Johnson (sarah@tech.com)

🏢 Organizations (1)
- Acme Corporation
```

### Search Capabilities

- **Deals**: Searches deal titles and descriptions
- **People**: Searches contact names and emails
- **Organizations**: Searches company names

## ⚙️ Configuration

Set up your Pipedrive API credentials.

### Accessing Configuration

Click **⚙️ Settings** in the top-right of any page.

### Configuration Steps

1. **API Token**
   - Get from: Settings → Personal Preferences → API in Pipedrive
   - Paste your token in the field
   - It will be hidden for security

2. **Company Domain**
   - Extract from your Pipedrive URL
   - If URL is `mycompany.pipedrive.com`, use `mycompany`
   - Just the subdomain, no `.pipedrive.com` suffix

3. **API Base URL**
   - Usually: `https://api.pipedrive.com/v1`
   - Only change if using custom endpoint

### Status Indicator

Look for **✓ Configured** or **✗ Not Configured** in the top-right.

## 🎯 API Service Architecture

Understanding how the app works internally.

### PipedriveService Class

Located in `app/services/pipedrive_service.rb`

**Key Methods:**

**Deals:**
```ruby
service = PipedriveService.new
service.get_deals(limit: 50)           # Fetch deals
service.get_deal(deal_id)              # Get specific deal
service.create_deal(params)            # Create new deal
service.search_deals("enterprise")     # Search deals
```

**People:**
```ruby
service.get_people(limit: 50)          # Fetch people
service.get_person(person_id)          # Get specific person
service.create_person(params)          # Create new person
service.search_people("john")          # Search people
```

**Organizations:**
```ruby
service.get_organizations(limit: 50)   # Fetch organizations
service.get_organization(org_id)       # Get specific organization
service.search_organizations("acme")   # Search organizations
```

**Configuration:**
```ruby
service.configured?                    # Check if API is set up
service.update_credentials(token, domain)  # Update credentials
```

### Controllers

Each feature has a dedicated controller:

- `DashboardController` - Dashboard overview
- `DealsController` - Deal CRUD operations
- `PeopleController` - Contact management
- `OrganizationsController` - Company info
- `SearchController` - Unified search
- `ConfigurationController` - API setup
- `ApplicationController` - Base controller with Pipedrive setup

### Views

HTML/ERB templates with Tailwind CSS:

```
app/views/
├── dashboard/          # Dashboard page
├── deals/              # Deal listing, creation, details
├── people/             # Contact listing, creation, details
├── organizations/      # Organization listing and details
├── search/             # Search results display
├── configuration/      # Configuration form
├── layouts/            # Main layout template
└── shared/             # Navbar, alerts, footer
```

## 🔄 Data Flow

### Creating a Deal

1. User fills form on `/deals/new`
2. Submits to `DealsController#create`
3. Controller calls `pipedrive_service.create_deal(params)`
4. PipedriveService makes API call to Pipedrive
5. Response is returned and displayed
6. User redirected to deals list on success

### Searching

1. User enters search term in navbar
2. Submits to `SearchController#index`
3. Search term passed to service methods
4. Service queries Pipedrive API for each type
5. Results aggregated and displayed
6. Results organized by type with counts

### Fetching Data

1. Page loads (e.g., `/deals`)
2. Controller calls `pipedrive_service.get_deals()`
3. Service makes API request via HTTParty
4. Pipedrive API returns JSON
5. Service parses and returns array
6. Controller passes to view
7. View renders data in HTML

## 🎨 UI Features

### Navigation Bar

- Logo and app title (links to dashboard)
- Main navigation menu
- Search bar
- Configuration status indicator
- Settings link

### Responsive Design

- Mobile-friendly layout
- Responsive tables and cards
- Touch-friendly navigation
- Works on all screen sizes

### Alerts and Feedback

- ✅ Success messages (green)
- ⚠️ Warning messages (yellow)
- ❌ Error messages (red)
- Configuration status badges

### Data Display

- **Tables**: For lists of items
- **Cards**: For grid layouts
- **Forms**: For data entry
- **Links**: For navigation
- **Badges**: For status indicators

## 📊 Data Models

### Deal Object

```json
{
  "id": 123,
  "title": "Enterprise Contract",
  "value": 250000,
  "currency": "USD",
  "status": "open",
  "person_id": 456,
  "org_id": 789,
  "add_time": "2024-01-15T10:30:00",
  "update_time": "2024-01-20T14:45:00"
}
```

### Person Object

```json
{
  "id": 456,
  "name": "John Smith",
  "email": "john@example.com",
  "phone": "+1-555-0123",
  "org_id": 789,
  "active_flag": true,
  "add_time": "2024-01-15T10:30:00",
  "update_time": "2024-01-20T14:45:00"
}
```

### Organization Object

```json
{
  "id": 789,
  "name": "Acme Corporation",
  "address": "123 Main St, City, State",
  "phone": "+1-555-9876",
  "country": "United States",
  "website": "acme.com",
  "add_time": "2024-01-15T10:30:00",
  "update_time": "2024-01-20T14:45:00"
}
```

## ⚡ Performance Features

### Pagination

- Default limit: 50 items per request
- Configurable in service calls
- Prevents large data loads

### Error Handling

- Graceful degradation
- User-friendly error messages
- Logging for debugging
- Fallback UI states

### Caching Opportunities

For production, consider:
- Redis caching of deal lists
- Cache invalidation on updates
- Background job processing
- Rate limit handling

## 🔐 Security Features

### Built-In Protections

- CSRF tokens on all forms
- XSS protection via template escaping
- SQL injection prevention via ORM
- Secure password fields
- Environment variable credentials

### Best Practices

- API token not stored in code
- HTTPS recommended for production
- Environment-based configuration
- Proper error messages without leaking data
- Rate limiting awareness

## 📚 Example Use Cases

### Use Case 1: Updating Quarterly Deal Pipeline

1. Go to Dashboard
2. Review deal statistics
3. Click "Deals" for detailed view
4. Create new deals for Q4 prospects
5. Update existing deal statuses
6. Use search to find specific clients

### Use Case 2: Adding New Client Contact

1. Click "People" in navigation
2. Click "+ New Person" button
3. Enter contact details
4. Link to organization
5. Confirm creation
6. Add associated deals

### Use Case 3: Finding All Deals for a Client

1. Use search bar with company name
2. Results show organization card
3. Click organization for details
4. Search again to find related deals
5. Or access from person details page

### Use Case 4: Managing Sales Pipeline

1. Visit Dashboard for overview
2. Navigate to Deals
3. Filter by status (Open deals)
4. Create new deal for prospect
5. Update existing deal value
6. Track progress to won status

## 🚀 Advanced Features

### Batch Operations

Not currently supported, but could be added:
- Bulk deal status updates
- Batch contact imports
- Mass organization updates

### Reports

Not currently included, but data available for:
- Deal win/loss analysis
- Sales pipeline value
- Contact activity tracking
- Organization size analysis

### Integrations

Could be extended to:
- Calendar synchronization
- Email integration
- Task management
- Document storage

## 📞 Getting Help

### In-App Help

- Configuration page has detailed instructions
- Navbar has clear navigation
- Links to Pipedrive documentation
- Error messages guide users

### External Resources

- README.md - Full project documentation
- CONFIGURATION.md - Setup details
- DEPLOYMENT.md - Deployment options
- Pipedrive API Docs - https://developers.pipedrive.com
