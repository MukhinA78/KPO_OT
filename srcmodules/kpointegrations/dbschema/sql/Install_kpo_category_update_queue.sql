IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('kpo_category_update_queue') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [kpo_category_update_queue](
	[id] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[queue_id] bigint NULL,
	[parameters] [nvarchar](max) NOT NULL,
	[data] [nvarchar](max) NOT NULL,
	[attempt_number] int NOT NULL DEFAULT 0,
	[next_attempt] [datetime] NULL,
	[status] int NULL,
	[status_msg] [nvarchar](max) NULL,
	[m_date] [datetime] NULL DEFAULT GETDATE()
) ON [PRIMARY]')
END