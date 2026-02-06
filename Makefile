KUBECONFIG := $(shell pwd)/kubeconfig
NAMESPACE  := espocrm
DB_POD     := espocrm-mariadb-0
DB_NAME    := espocrm
DB_USER    := espocrm
DB_PASS    := password
BACKUP_DIR := backups
TIMESTAMP  := $(shell date +%Y%m%d-%H%M%S)
BACKUP_FILE := $(BACKUP_DIR)/$(DB_NAME)-$(TIMESTAMP).sql

export KUBECONFIG

.PHONY: backup restore db-info

backup:
	@mkdir -p $(BACKUP_DIR)
	@echo "Creating backup of database '$(DB_NAME)' ..."
	kubectl exec -n $(NAMESPACE) $(DB_POD) -- mariadb-dump -u $(DB_USER) -p$(DB_PASS) $(DB_NAME) > $(BACKUP_FILE)
	@echo "Backup saved: $(BACKUP_FILE) ($$(du -h $(BACKUP_FILE) | cut -f1))"

restore:
ifndef RESTORE_FILE
	$(error Please specify RESTORE_FILE, e.g.: make restore RESTORE_FILE=backups/espocrm-20260206-120449.sql)
endif
	@test -f $(RESTORE_FILE) || { echo "ERROR: File $(RESTORE_FILE) not found."; exit 1; }
	@echo "Restoring '$(RESTORE_FILE)' to pod '$(DB_POD)' ..."
	kubectl cp $(RESTORE_FILE) $(NAMESPACE)/$(DB_POD):/tmp/restore.sql
	kubectl exec -n $(NAMESPACE) $(DB_POD) -- sh -c 'mariadb -u $(DB_USER) -p$(DB_PASS) $(DB_NAME) < /tmp/restore.sql'
	kubectl exec -n $(NAMESPACE) $(DB_POD) -- rm /tmp/restore.sql
	@echo "Restore completed."

db-info:
	@echo "=== Database Analysis: $(DB_NAME) on $(DB_POD) ==="
	@echo ""
	@echo "--- Table Count ---"
	@kubectl exec -n $(NAMESPACE) $(DB_POD) -- mariadb -u $(DB_USER) -p$(DB_PASS) $(DB_NAME) \
		-e "SELECT COUNT(*) AS tables FROM information_schema.tables WHERE table_schema = '$(DB_NAME)';"
	@echo ""
	@echo "--- Row Counts (Top 20) ---"
	@kubectl exec -n $(NAMESPACE) $(DB_POD) -- mariadb -u $(DB_USER) -p$(DB_PASS) $(DB_NAME) \
		-e "SELECT table_name AS table_name, table_rows AS row_count FROM information_schema.tables WHERE table_schema = '$(DB_NAME)' ORDER BY table_rows DESC LIMIT 20;"
	@echo ""
	@echo "--- Database Size ---"
	@kubectl exec -n $(NAMESPACE) $(DB_POD) -- mariadb -u $(DB_USER) -p$(DB_PASS) $(DB_NAME) \
		-e "SELECT ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) AS size_mb FROM information_schema.tables WHERE table_schema = '$(DB_NAME)';"
