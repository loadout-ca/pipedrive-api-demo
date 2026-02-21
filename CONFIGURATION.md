# Configuration Guide

This guide explains how to configure the Pipedrive API Demo application with your Pipedrive credentials.

## Prerequisites

- Active Pipedrive account
- Admin or appropriate permissions
- API access enabled in your Pipedrive account

## Step-by-Step Setup

### 1. Get Your Pipedrive API Credentials

#### Finding Your API Token

1. Log in to your Pipedrive account
2. Click on your **profile icon** (top-right corner)
3. Select **Personal preferences**
4. Click on the **API** tab
5. Copy your **API token** (it's a long alphanumeric string)

**Important**: Keep your API token secret! It grants full access to your Pipedrive data.

#### Finding Your Company Domain

Your company domain is the subdomain from your Pipedrive URL:

- If your URL is `https://acme.pipedrive.com`, your domain is `acme`
- If your URL is `https://mycompany.pipedrive.com`, your domain is `mycompany`

### 2. Configure the Application

#### Option A: Web Interface (Easiest)

1. Start the application: `rails server`
2. Navigate to `http://localhost:3000`
3. Click the **⚙️ Settings** link in the top-right
4. Fill in your API token and company domain
5. Click **Save Configuration**
6. Restart the application for changes to take effect

#### Option B: Environment Variables (Recommended for Production)

Add to your `.env` file or set in your deployment environment:

```bash
export PIPEDRIVE_API_TOKEN="abcd1234efgh5678ijkl9012mnop3456"
export PIPEDRIVE_COMPANY_DOMAIN="mycompany"
export PIPEDRIVE_API_BASE_URL="https://api.pipedrive.com/v1"  # Optional
```

Then restart the application.

#### Option C: Docker Environment Variables

If deploying with Docker, set these in your `docker-compose.yml` or deployment configuration:

```yaml
environment:
  PIPEDRIVE_API_TOKEN: "your_token_here"
  PIPEDRIVE_COMPANY_DOMAIN: "your_domain"
  PIPEDRIVE_API_BASE_URL: "https://api.pipedrive.com/v1"
```

### 3. Verify Configuration

After configuring:

1. Visit the dashboard: `http://localhost:3000`
2. You should see a **✓ Configured** status in the top-right
3. You should see data from your Pipedrive account loaded

If you see **✗ Not Configured**, check:
- API token is correct
- Company domain is correct (just the subdomain, no ".pipedrive.com")
- Application was restarted after configuration changes

## Configuration Reference

### Application Config File

Edit `config/application.rb` to customize default settings:

```ruby
module PipedriveApiDemo
  class Application < Rails::Application
    config.pipedrive = {
      api_base_url: ENV.fetch("PIPEDRIVE_API_BASE_URL", "https://api.pipedrive.com/v1"),
      api_token: ENV.fetch("PIPEDRIVE_API_TOKEN", ""),
      company_domain: ENV.fetch("PIPEDRIVE_COMPANY_DOMAIN", "")
    }
  end
end
```

### Environment Variables

| Variable | Required | Description | Example |
|----------|----------|-------------|---------|
| `PIPEDRIVE_API_TOKEN` | Yes | Your Pipedrive API token | `abc123def456` |
| `PIPEDRIVE_COMPANY_DOMAIN` | Yes | Your company subdomain | `mycompany` |
| `PIPEDRIVE_API_BASE_URL` | No | API endpoint (rarely changed) | `https://api.pipedrive.com/v1` |
| `RAILS_ENV` | No | Rails environment | `development`, `production` |
| `DATABASE_URL` | No | Database connection string | `sqlite3://db/app.sqlite3` |

## API Credentials Security

### Best Practices

1. **Never commit credentials to Git** - Use `.env.local` for local development
2. **Use environment variables** - Set in production via your deployment platform
3. **Rotate tokens regularly** - Log in to Pipedrive and regenerate your API token
4. **Use least privilege** - Consider what access your app actually needs
5. **Monitor API usage** - Check Pipedrive logs for suspicious activity

### For Production Deployment

- Use a secrets management service (AWS Secrets Manager, HashiCorp Vault, etc.)
- Set environment variables through your deployment platform
- Never use `.env` files in production
- Encrypt sensitive data in your application

## Troubleshooting Configuration

### "API token is invalid"

- Verify the token is copied correctly
- Check for extra spaces before/after the token
- Log in to Pipedrive and regenerate a new token

### "Company domain not found"

- Ensure you're using just the subdomain (not the full URL)
- Correct: `mycompany`
- Incorrect: `mycompany.pipedrive.com`

### "Not Configured" appears in UI

Possible causes:

1. Environment variables not set
2. Application not restarted after configuration
3. `.env` file not being read
4. Credentials cleared

**Solution**: 
- Re-enter credentials via `/configuration` page
- Restart the application: `rails server`

### App shows cached data after config change

**Solution**: 
Restart the Rails server to reload environment variables:

```bash
# Stop the server (Ctrl+C)
# Start it again
rails server
```

## Advanced Configuration

### Custom API Endpoint

If using a proxy or custom Pipedrive deployment:

```bash
export PIPEDRIVE_API_BASE_URL="https://custom.api.pipedrive.com/v1"
```

### Multiple Environments

Create separate environment files:

```bash
# Development
.env.development

# Staging  
.env.staging

# Production
.env.production

# Local (never commit)
.env.local
```

Load with:

```bash
source .env.${RAILS_ENV}
rails server -e ${RAILS_ENV}
```

### Docker Configuration

In `Dockerfile`:

```dockerfile
ENV PIPEDRIVE_API_TOKEN=your_token
ENV PIPEDRIVE_COMPANY_DOMAIN=your_domain
```

Or better, in docker-compose.yml:

```yaml
services:
  app:
    environment:
      PIPEDRIVE_API_TOKEN: ${PIPEDRIVE_API_TOKEN}
      PIPEDRIVE_COMPANY_DOMAIN: ${PIPEDRIVE_COMPANY_DOMAIN}
```

## API Rate Limiting

Pipedrive has rate limits on their API. The demo application doesn't implement caching, but for production:

1. Implement Redis caching:
   ```ruby
   cached_deals = Rails.cache.fetch("deals", expires_in: 1.hour) do
     pipedrive_service.get_deals
   end
   ```

2. Use background jobs for heavy operations
3. Monitor API response times

## Testing Configuration

To test your configuration:

```ruby
# In Rails console
rails console

# Test the service
service = PipedriveService.new
service.configured? # Should return true

# Try to fetch data
deals = service.get_deals
puts deals.inspect
```

## Getting Help

### Pipedrive Support

- [Pipedrive Help Center](https://support.pipedrive.com)
- [API Documentation](https://developers.pipedrive.com)

### Gem Support

- [pipedrive-api GitHub](https://github.com/loadout-ca/pipedrive-api)
- [Issue Tracker](https://github.com/loadout-ca/pipedrive-api/issues)

### Rails Support

- [Rails Guides](https://guides.rubyonrails.org)
- [Rails API](https://api.rubyonrails.org)
