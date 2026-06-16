IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDM_WWork_Extension' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_DDM_WWork_Extension(
		ID bigint IDENTITY,
		CtrlWorkID bigint not null,
		CtrlSubWorkID bigint null,
		CtrlTaskID int null,
		WorkID bigint null,
		SubWorkID bigint null,
		TaskID int null,
		StatusID int null,
		DisciplinesIDS nvarchar(max) null,
		DDMID int null,
		DisciplineID int null,
		eDate datetime DEFAULT GETDATE()
	)
	ON [PRIMARY]'
	)
END