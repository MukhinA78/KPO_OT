IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PSR_Settings') AND type = 'U')
BEGIN
	EXEC(
		'DROP TABLE [KPO_PSR_Settings]'
	)
END