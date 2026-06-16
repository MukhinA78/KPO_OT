IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KUAFChildren_KPOExt') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KUAFChildren_KPOExt (
	  ID bigint NOT NULL,
	  ChildID bigint NOT NULL,
	  FromDate datetime NOT NULL,
	  ToDate datetime NOT NULL
	)
	ON [PRIMARY]')
END