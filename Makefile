.PHONY: validate secrets backup

validate:
	bash scripts/validate.sh

secrets:
	bash scripts/generate-secrets.sh

backup:
	bash scripts/backup.sh

