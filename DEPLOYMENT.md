# Deployment Guide

This guide covers deploying the Pipedrive API Demo application to various platforms.

## Quick Deploy Commands

### Local Development

```bash
# Install dependencies
bundle install

# Setup database
rails db:create db:migrate

# Configure Pipedrive
export PIPEDRIVE_API_TOKEN="your_token"
export PIPEDRIVE_COMPANY_DOMAIN="your_domain"

# Start server
rails server
```

Visit: http://localhost:3000

## Heroku Deployment

### Prerequisites

- Heroku account
- Heroku CLI installed

### Deploy Steps

```bash
# Create Heroku app
heroku create pipedrive-api-demo

# Set environment variables
heroku config:set PIPEDRIVE_API_TOKEN=your_token
heroku config:set PIPEDRIVE_COMPANY_DOMAIN=your_domain

# Deploy
git push heroku main

# Run migrations
heroku run rails db:migrate

# View logs
heroku logs -t
```

Visit: https://pipedrive-api-demo.herokuapp.com

## Docker Deployment

### Build Docker Image

```bash
docker build -t pipedrive-api-demo .
```

### Run Container

```bash
docker run -p 3000:3000 \
  -e PIPEDRIVE_API_TOKEN=your_token \
  -e PIPEDRIVE_COMPANY_DOMAIN=your_domain \
  pipedrive-api-demo
```

### Docker Compose

```bash
docker-compose up --build
```

See `docker-compose.yml` for configuration.

## Kamal Deployment

### Prerequisites

- Kamal installed: `gem install kamal`
- Docker running
- SSH access to server
- SSH key configured in `config/deploy.yml`

### Setup

1. Edit `config/deploy.yml`:
   - Set `servers.web` with your server IP
   - Configure registry/image settings
   - Set secrets

2. Set environment secrets:
   ```bash
   kamal secrets:push
   ```

3. Deploy:
   ```bash
   kamal deploy
   ```

4. View logs:
   ```bash
   kamal logs -f
   ```

## AWS Elastic Beanstalk

### Setup

```bash
# Install EB CLI
brew install awsebcli

# Initialize
eb init -p "Ruby 3.3 running on 64bit Amazon Linux 2"

# Create environment
eb create pipedrive-demo

# Deploy
eb deploy

# Configure environment variables
eb setenv PIPEDRIVE_API_TOKEN=your_token PIPEDRIVE_COMPANY_DOMAIN=your_domain

# View logs
eb logs

# Open in browser
eb open
```

## DigitalOcean App Platform

### Setup

1. Push code to GitHub
2. Go to DigitalOcean App Platform
3. Create new app from GitHub repo
4. Configure build command:
   ```bash
   bundle install && rails db:migrate
   ```
5. Set environment variables:
   - `PIPEDRIVE_API_TOKEN`
   - `PIPEDRIVE_COMPANY_DOMAIN`
   - `SECRET_KEY_BASE` (generate with `rails secret`)
6. Deploy

## Production Checklist

- [ ] Environment variables configured
- [ ] Database migrations run
- [ ] SECRET_KEY_BASE set
- [ ] HTTPS/SSL configured
- [ ] Security headers configured
- [ ] API rate limiting implemented
- [ ] Logging configured
- [ ] Backup strategy in place
- [ ] Monitoring/alerting setup
- [ ] Database backups enabled

## Environment Variables

### Required

```bash
PIPEDRIVE_API_TOKEN          # Pipedrive API token
PIPEDRIVE_COMPANY_DOMAIN     # Company subdomain
SECRET_KEY_BASE              # Rails secret (production)
```

### Optional

```bash
PIPEDRIVE_API_BASE_URL       # Custom API endpoint
RAILS_LOG_LEVEL              # Log level (debug, info, warn, error)
DATABASE_URL                 # Custom database
```

## SSL/HTTPS Configuration

### Nginx

```nginx
server {
    listen 443 ssl http2;
    server_name example.com;

    ssl_certificate /path/to/cert.pem;
    ssl_certificate_key /path/to/key.pem;

    location / {
        proxy_pass http://app:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto https;
    }
}
```

### Rails Configuration

```ruby
# config/environments/production.rb
config.force_ssl = true
config.ssl_options = { hsts: { max_age: 31536000 } }
```

## Database Backup

### SQLite (Local)

```bash
cp db/production.sqlite3 db/production.sqlite3.backup
```

### Automated Backups

Use your hosting provider's backup features:
- Heroku: Automated backups
- DigitalOcean: Database backups
- AWS: RDS automated backups

## Performance Optimization

### Enable Caching

```ruby
# config/environments/production.rb
config.cache_store = :redis_store
config.action_view.cache_digest_format = :digest
```

### Asset Precompilation

```bash
RAILS_ENV=production rails assets:precompile
```

### Database Indexing

```ruby
# db/migrate/xxx_add_indexes.rb
add_index :deals, :status
add_index :people, :email
add_index :organizations, :name
```

## Monitoring & Logging

### Application Performance

Set up monitoring with:
- New Relic
- DataDog
- Scout
- AppSignal

### Log Aggregation

Configure with:
- Papertrail
- LogDNA
- Splunk
- ELK Stack

## Troubleshooting Deployments

### App won't start

```bash
# Check logs
heroku logs -t

# SSH into app
heroku run bash

# Run migrations
heroku run rails db:migrate
```

### Database errors

```bash
# Reset database (careful!)
heroku pg:reset DATABASE
heroku run rails db:migrate

# Check database
heroku pg:info
```

### Environment variable issues

```bash
# List all variables
heroku config

# Check specific variable
heroku config:get VARIABLE_NAME
```

## Rollback Procedures

### Heroku

```bash
# View releases
heroku releases

# Rollback to previous release
heroku releases:rollback
```

### Docker/Kamal

```bash
# View recent deployments
kamal deploy --dry-run

# Rollback
kamal rollback
```

## Security Considerations

1. **Never commit credentials** - Use environment variables
2. **Enable HTTPS** - Always use SSL/TLS
3. **Rate limiting** - Implement on API calls
4. **CORS headers** - Restrict access
5. **SQL injection** - Rails ORM prevents by default
6. **XSS protection** - Rails templates escaped by default
7. **CSRF tokens** - Enabled by default in Rails
8. **Security updates** - Keep gems updated

## Additional Resources

- [Rails Deployment Guide](https://guides.rubyonrails.org/deployment.html)
- [Heroku Dev Center](https://devcenter.heroku.com)
- [DigitalOcean Docs](https://docs.digitalocean.com)
- [Docker Docs](https://docs.docker.com)
- [Kamal Documentation](https://kamal-deploy.org)
