IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPOHR_XML_Attributes_Map') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPOHR_XML_Attributes_Map]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPOHR_XML_Dictionaries_Map') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPOHR_XML_Dictionaries_Map]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_PermissionsMapping') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_HR_PermissionsMapping]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_Binders_TO_Workspaces_History') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_Binders_TO_Workspaces_History]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_Classification_Cache') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_HR_Classification_Cache]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPOHR_XML_EmployeeAttributes_Map') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPOHR_XML_EmployeeAttributes_Map]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_CV_Exported_History') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_HR_CV_Exported_History]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_RoleChange_History') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_HR_RoleChange_History]
	')
END