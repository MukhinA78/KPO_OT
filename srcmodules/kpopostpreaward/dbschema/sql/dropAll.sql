IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_ScoresMap') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_PPA_ScoresMap]
	')
END
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_ScoresData') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_PPA_ScoresData]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_ScoresHistory') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_PPA_ScoresHistory]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_ReportsHistory') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_PPA_ReportsHistory]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_WFHistory') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_PPA_WFHistory]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_UMDelegates') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_PPA_UMDelegates]
	')
END