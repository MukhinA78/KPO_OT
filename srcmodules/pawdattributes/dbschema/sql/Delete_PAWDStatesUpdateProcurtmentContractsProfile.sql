IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDStatesUpdateProcurtmentContractsProfile') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDStatesUpdateProcurtmentContractsProfile]
	')
END