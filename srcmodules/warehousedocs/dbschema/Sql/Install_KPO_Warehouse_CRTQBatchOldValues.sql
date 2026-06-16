IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_Warehouse_CRTQBatchOldValues') AND type = 'U')
BEGIN
	EXEC(
		'CREATE TABLE KPO_Warehouse_CRTQBatchOldValues (
		RecordID bigint IDENTITY,
		DataID bigint NOT NULL,
		Batch varchar(32),
		Material varchar(32),
		CONSTRAINT PK_KPO_Warehouse_CRTQBatchOldValues_RecordID PRIMARY KEY CLUSTERED (RecordID)
	)
	ON [PRIMARY]')
END