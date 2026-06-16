IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_ScoresMap') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_PPA_ScoresMap]
	')
END