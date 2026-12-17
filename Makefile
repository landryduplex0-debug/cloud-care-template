.PHONY: setup up down logs ps backup test-restore config
setup: ; test -f .env || cp .env.example .env; echo "Edit .env now"
up: ; docker compose up -d --build
down: ; docker compose down
logs: ; docker compose logs -f
ps: ; docker compose ps
backup: ; ./scripts/backup.sh
test-restore: ; ./scripts/test-restore.sh
config: ; docker compose config --quiet && echo "compose file OK"
