IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('kpo_logtable') AND type = 'U')
BEGIN
	EXEC('
	CREATE TABLE kpo_logtable(
				id bigint IDENTITY(1,1) NOT NULL,
				server_name nvarchar(64) NOT NULL,
				logger nvarchar(64) NOT NULL,
				mdate datetime NOT NULL, 
				log_level nvarchar(32) NOT NULL,
				message nvarchar(max) NOT NULL,
				nodeid bigint,
				workid bigint,
				subworkid bigint,
				taskid int,
				timing nvarchar(16)
				)ON [PRIMARY]
	')
	EXEC('CREATE INDEX kpo_logtable_logger ON kpo_logtable (logger)  ON [PRIMARY]')
	EXEC('CREATE INDEX kpo_logtable_mdate ON kpo_logtable (mdate)  ON [PRIMARY]')
	EXEC('CREATE INDEX kpo_logtable_nodeid ON kpo_logtable (nodeid)  ON [PRIMARY]')
	EXEC('CREATE INDEX kpo_logtable_workid ON kpo_logtable (workid)  ON [PRIMARY]')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('kpo_log_settings') AND type = 'U')
BEGIN
	EXEC('
	CREATE TABLE kpo_log_settings (
	    ID INT IDENTITY(1,1) NOT NULL,
	    LOGGER NVARCHAR(64) NOT NULL,
	    ENABLE_DB_LOG BIT DEFAULT 1 NOT NULL,
	    ENABLE_FILE_LOG BIT DEFAULT 1 NOT NULL,
	    DB_LOG_LEVEL TINYINT DEFAULT 1 NOT NULL,
	    FILE_LOG_LEVEL TINYINT DEFAULT 1 NOT NULL
		) ON [PRIMARY]
	')
END