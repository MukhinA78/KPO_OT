IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_Warehouse_CRTQBatchOldValues') AND type = 'U')
BEGIN
	EXEC(
		'DROP TABLE [KPO_Warehouse_CRTQBatchOldValues]'
	)
END
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_Warehouse_CRTQueue') AND type = 'U')
BEGIN
	EXEC(
		'DROP TABLE [KPO_Warehouse_CRTQueue]'
	)
END
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_Warehouse_CRTLog') AND type = 'U')
BEGIN
	EXEC(
		'DROP TABLE [KPO_Warehouse_CRTLog]'
	)
END