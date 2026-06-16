IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDAttributesSAPAttrMapping') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDAttributesSAPAttrMapping]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDDocNumbers') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDDocNumbers]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDRegNumberRules') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDRegNumberRules]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDStatesUpdateProcurtmentContractsProfile') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDStatesUpdateProcurtmentContractsProfile]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDMailContractLog') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PAWDMailContractLog]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('CNPProfileBuyersChange') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [CNPProfileBuyersChange]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_SysNameAssignedNodes') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_SysNameAssignedNodes]
	')
END
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_SysNameAttributeSeq') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_SysNameAttributeSeq]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('regNumBlock') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [regNumBlock]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_SysNameBlock') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_SysNameBlock]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PATCH_OpenLinks') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_PATCH_OpenLinks]
	')
END