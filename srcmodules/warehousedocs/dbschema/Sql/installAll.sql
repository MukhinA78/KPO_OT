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
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_Warehouse_CRTQueue') AND type = 'U')
BEGIN
	EXEC(
		'CREATE TABLE KPO_Warehouse_CRTQueue (
		RecordID bigint IDENTITY,
		DataID bigint,
		Batch varchar(32) NOT NULL,
		Material varchar(32) NOT NULL,
		Cdate datetime NOT NULL DEFAULT (getdate()),
		IterationToday int NOT NULL DEFAULT (0),
		[Order] int NOT NULL DEFAULT (0),
		Iteration int NOT NULL DEFAULT (0),
		CONSTRAINT PK_KPO_Warehouse_CRTQueue_RecordID PRIMARY KEY CLUSTERED (RecordID)
	)
	ON [PRIMARY]')
END
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_Warehouse_CRTLog') AND type = 'U')
BEGIN
	EXEC(
		'CREATE TABLE KPO_Warehouse_CRTLog (
		RecordID bigint IDENTITY,
		Message nvarchar(255) NOT NULL,
		DataID bigint NULL,
		Batch varchar(32) NULL,
		Material varchar(32) NULL,
		Status varchar(32) NULL,
		Date datetime NOT NULL DEFAULT getdate()
	)
	ON [PRIMARY]')
END