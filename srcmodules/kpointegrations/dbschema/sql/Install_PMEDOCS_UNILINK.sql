
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDOCS_UNILINK') AND type = 'U')
BEGIN
	EXEC('
		CREATE TABLE [PMEDOCS_UNILINK](
			[DocID] [bigint] NOT NULL,
			[MajorVer] [int] NULL,
			[MinorVer] [int] NULL,
			[IsMajorMinorVer] [int] NULL,
			[Ver] [int] NULL ) 
	')
END