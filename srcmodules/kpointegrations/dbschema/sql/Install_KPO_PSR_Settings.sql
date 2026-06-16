IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PSR_Settings') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_PSR_Settings](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[CategoryID] [bigint] NOT NULL,
	[PRAttrID] [int] NOT NULL,
	[AttrIDList] [nvarchar](50) NOT NULL
)')
END
