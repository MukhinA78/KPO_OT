IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('kpo_category_update_queue') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [kpo_category_update_queue]
		')
END