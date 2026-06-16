IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('kpo_logtable') AND type = 'U')
		BEGIN
			EXEC ('DROP TABLE [kpo_logtable]')
		END	
		
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('kpo_log_settings') AND type = 'U')
		BEGIN
			EXEC ('DROP TABLE [kpo_log_settings]')
		END	