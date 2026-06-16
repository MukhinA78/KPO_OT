IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_EDPM_DDMDocumentsRoles' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_EDPM_DDMDocumentsRoles(
		ID bigint IDENTITY,
		DocumentID bigint not null,
		DisciplineID int null,
		DisciplineText nvarchar(max) null,
		RoleID int null,
		RoleText nvarchar(max) null
	)
	ON [PRIMARY]'
	)
END