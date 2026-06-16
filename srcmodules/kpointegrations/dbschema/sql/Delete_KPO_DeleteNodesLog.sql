IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_DeleteNodesLog') AND type = 'U')
BEGIN
	EXEC(
		'DROP TABLE [KPO_DeleteNodesLog]'
	)
END