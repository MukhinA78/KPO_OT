IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDPermTemplatesIDS') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDPermTemplatesIDS](
	[ID] [bigint] NOT NULL
	)
	INSERT INTO [PAWDPermTemplatesIDS]( ID ) VALUES ( 1 )
')

END 