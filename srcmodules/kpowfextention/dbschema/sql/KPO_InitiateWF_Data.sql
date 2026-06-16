IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_InitiateWF_Data') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_InitiateWF_Data](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[NodeID] [bigint] NULL,
	[UserID] [bigint] NULL,
	[OriginalMapID] [bigint] NULL,
	[WorkID] [bigint] NULL,
	[InitiatedDate] [datetime] NULL
)')
END