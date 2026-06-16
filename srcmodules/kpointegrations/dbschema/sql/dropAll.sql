IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPOFolderOrganizeSettings') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPOFolderOrganizeSettings]
	')
END

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_DeleteNodesLog') AND type = 'U')
BEGIN
	EXEC(
		'DROP TABLE [KPO_DeleteNodesLog]'
	)
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PSR_Settings') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_PSR_Settings]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDOCS_UNILINK') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDOCS_UNILINK]
		')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_SignDelete_History') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_SignDelete_History]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('kpo_category_update_queue') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [kpo_category_update_queue]
		')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('kpo_category_update_queues_info') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [kpo_category_update_queues_info]
		')
END