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