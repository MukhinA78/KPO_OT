IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('kpo_category_update_queues_info') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [kpo_category_update_queues_info](
	[id] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[queue_description] [nvarchar](max) NULL,
	[count_items] bigint NOT NULL,
	[m_date] [datetime] NULL DEFAULT GETDATE()
) ON [PRIMARY]')
END