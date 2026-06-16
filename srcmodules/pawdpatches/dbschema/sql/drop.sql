IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPODefaultSortColumns') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPODefaultSortColumns]
	')
END