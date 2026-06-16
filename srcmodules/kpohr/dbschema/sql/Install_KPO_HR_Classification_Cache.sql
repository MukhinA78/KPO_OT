IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_Classification_Cache') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_HR_Classification_Cache](
	[CacheID] [bigint] NOT NULL,
	[CacheValue] [nvarchar](max) NULL,
	[CreateDate] [datetime] DEFAULT GETDATE() 
) ON [PRIMARY]')
END