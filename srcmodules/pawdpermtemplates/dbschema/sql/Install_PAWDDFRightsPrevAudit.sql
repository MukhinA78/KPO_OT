IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDDFRightsPrevAudit') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDDFRightsPrevAudit](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[DataID] [bigint] NOT NULL,
	[UGID] [bigint] NOT NULL,
	[mask] [int] NULL 
)')
END 