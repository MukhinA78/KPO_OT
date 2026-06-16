IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('CNPProfileBuyersChange') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [CNPProfileBuyersChange](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[NodeID] [bigint] NULL
)')
END