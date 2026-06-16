IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPODefaultSortColumns') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPODefaultSortColumns (
	  	[ID] [bigint] IDENTITY(1,1) NOT NULL,
		[UserID] [int] NOT NULL,
		[SubType] [int] NULL,
		[Sort] [nvarchar]( 100 ) NOT NULL
	) ON [PRIMARY]')
END