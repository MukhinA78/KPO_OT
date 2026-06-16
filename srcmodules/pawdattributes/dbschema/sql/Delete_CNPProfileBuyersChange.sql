IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('CNPProfileBuyersChange') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [CNPProfileBuyersChange]
	')
END