# HSM API Service - Docker Deployment Guide

This guide covers the Docker deployment of the HSM API Service using the modern Ubuntu-based container.

## Features

- **Multi-stage build**: Optimized image size by separating build and runtime dependencies
- **Security hardened**: Runs as non-root user with minimal capabilities
- **Production ready**: Includes health checks, resource limits, and proper logging
- **Based on Ubuntu 22.04**: Better compatibility and long-term support
- **BuildKit support**: Faster builds with improved caching

## Quick Start

### Prerequisites

- Docker Engine 20.10+ (with BuildKit support)
- Docker Compose v2.0+
- 1GB free disk space
- Ports 8000 available

### 1. Environment Setup

```bash
# Copy environment template
cp .env.example .env

# Edit with your values (optional)
nano .env

# Set your user ID and group ID for proper file permissions
echo "USER_ID=$(id -u)" >> .env
echo "GROUP_ID=$(id -g)" >> .env
```

### 2. Configuration

```bash
# Create configuration from example
cp conf.yml.example conf.yml

# Edit configuration as needed
nano conf.yml
```

### 3. Build and Run

```bash
# Build the image
docker-compose build

# Start the service
docker-compose up -d

# View logs
docker-compose logs -f

# Check health
docker-compose ps
```

### 4. Verify Installation

```bash
# Test the API endpoint
curl http://localhost:8000/

# Check container health
docker inspect --format='{{.State.Health.Status}}' hsm-api-service
```

## Architecture

### Container Structure

```
hsm-api-service
├── Nginx (reverse proxy) :8000
├── Hypercorn (ASGI server) :8001
│   └── FastAPI application
├── SoftHSM (software HSM)
└── Supervisor (process manager)
```

### Volumes

- `./conf.yml` → `/src/conf.yml` - Application configuration
- `./app` → `/src/app` - Application code (development only)
- `./secrets` → `/src/secrets` - Persistent secrets and PKI
- `hsm-data` → `/var/lib/softhsm` - SoftHSM token storage
- `./logs` → `/var/log/nginx` - Nginx access/error logs

## Advanced Usage

### Development Mode

```bash
# Run with live code reloading
docker-compose up

# Execute commands inside container
docker-compose exec hsm-api-service bash

# View specific logs
docker-compose logs -f hsm-api-service
```

### Production Deployment

For production, consider these modifications:

1. **Remove development volumes** from `docker-compose.yml`:
   ```yaml
   # Comment out or remove this line
   # - ./app:/src/app:ro
   ```

2. **Use specific image tags**:
   ```yaml
   image: hsm-api-service:0.2.3
   ```

3. **Configure resource limits** based on your load:
   ```yaml
   deploy:
     resources:
       limits:
         cpus: '4'
         memory: 2G
   ```

4. **Set up external secrets management** (e.g., Docker Secrets, HashiCorp Vault)

5. **Use reverse proxy** (e.g., Traefik, Nginx) for SSL termination

### Custom Build Arguments

```bash
# Build with custom Python version or dependencies
docker-compose build --build-arg USER_ID=2000 --build-arg GROUP_ID=2000

# Build without cache
docker-compose build --no-cache
```

### Scaling (with load balancer)

```bash
# Scale the service (requires external load balancer)
docker-compose up -d --scale hsm-api-service=3
```

## Troubleshooting

### Container won't start

```bash
# Check logs
docker-compose logs

# Inspect container
docker-compose ps -a

# Check configuration
docker-compose config
```

### Permission issues

```bash
# Fix ownership of secrets directory
sudo chown -R $(id -u):$(id -g) ./secrets

# Rebuild with correct user IDs
docker-compose build --build-arg USER_ID=$(id -u) --build-arg GROUP_ID=$(id -g)
```

### SoftHSM initialization fails

```bash
# Remove existing tokens and reinitialize
rm -rf ./secrets/*
docker-compose restart
```

### Health check failing

```bash
# Check if services are running inside container
docker-compose exec hsm-api-service supervisorctl status

# Test internal connectivity
docker-compose exec hsm-api-service curl http://localhost:8001/

# Check nginx configuration
docker-compose exec hsm-api-service nginx -t
```

## Maintenance

### Backup

```bash
# Backup secrets and configuration
tar -czf hsm-backup-$(date +%Y%m%d).tar.gz secrets/ conf.yml

# Backup volumes
docker run --rm -v hsm-api-data:/data -v $(pwd):/backup ubuntu tar -czf /backup/hsm-data-backup.tar.gz -C /data .
```

### Updates

```bash
# Pull latest changes
git pull

# Rebuild image
docker-compose build --no-cache

# Restart with new image
docker-compose down
docker-compose up -d
```

### Cleanup

```bash
# Stop and remove containers
docker-compose down

# Remove volumes (WARNING: deletes all data)
docker-compose down -v

# Remove images
docker rmi hsm-api-service:latest

# Clean up build cache
docker builder prune
```

## Security Considerations

1. **TLS/SSL**: Configure nginx with proper SSL certificates in production
2. **Secrets**: Never commit `conf.yml` or files in `secrets/` directory
3. **Network**: Use Docker networks to isolate services
4. **Updates**: Regularly update base image and dependencies
5. **Monitoring**: Set up proper monitoring and alerting
6. **Access Control**: Implement proper authentication and authorization
7. **Firewall**: Configure host firewall to restrict access

## Performance Tuning

### Resource Limits

Adjust in `docker-compose.yml`:

```yaml
deploy:
  resources:
    limits:
      cpus: '4'      # Maximum CPU cores
      memory: 2G     # Maximum memory
    reservations:
      cpus: '1'      # Minimum CPU cores
      memory: 512M   # Minimum memory
```

### Nginx Configuration

Edit `docker/nginx/nginx.conf` for:
- Worker processes
- Connection limits
- Buffer sizes
- Caching strategies

### Hypercorn Configuration

Edit `docker/hypercorn-config.toml` for:
- Worker count
- Keep-alive timeout
- Max requests per worker

## Monitoring

### Health Checks

```bash
# Docker health status
docker inspect --format='{{json .State.Health}}' hsm-api-service | jq

# Application health
curl http://localhost:8000/
```

### Metrics

Consider integrating:
- Prometheus for metrics collection
- Grafana for visualization
- ELK/EFK stack for log aggregation

### Logs

```bash
# Follow logs
docker-compose logs -f

# Filter logs
docker-compose logs -f hsm-api-service | grep ERROR

# Export logs
docker-compose logs --no-color > logs/export.log
```

## API Documentation

Once running, access interactive API documentation at:
- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

## Support

For issues and questions:
- Email: helpdesk@rdobeheer.nl
- URL: https://helpdesk.rdobeheer.nl

## License

Apache 2.0 - See LICENSE file for details

