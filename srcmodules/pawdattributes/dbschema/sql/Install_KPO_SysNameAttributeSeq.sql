IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_SysNameAttributeSeq') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_SysNameAttributeSeq](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[CatID] [int] NOT NULL,
	[DefSeq] [nvarchar](248) NOT NULL,
	[Seq] [bigint] NULL,
	[GenDate] [datetime] NOT NULL
)')
END 