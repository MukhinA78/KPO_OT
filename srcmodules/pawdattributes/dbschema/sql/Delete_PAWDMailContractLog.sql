IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDMailContractLog') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDMailContractLog]
	')
END