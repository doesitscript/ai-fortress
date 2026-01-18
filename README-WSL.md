# WSL Docker Compose Usage

## Fixed: Docker Compose is now installed in WSL

**Docker Compose version:** v5.0.1

## Usage

In WSL, use **`docker-compose`** (with hyphen):

```bash
docker-compose up
docker-compose down
docker-compose ps
docker-compose logs
```

## Alternative: Use alias (after reloading shell)

If you want to use `docker compose` (with space), reload your shell:

```bash
source ~/.bashrc
```

Then you can use:
```bash
docker compose up
```

## Quick Commands

```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down

# Restart a service
docker-compose restart langfuse
```

## Note

- Docker Compose V2 (`docker compose` with space) is not available in WSL
- Use `docker-compose` (with hyphen) instead
- The alias in `~/.bashrc` allows `docker compose` to work after reloading shell



