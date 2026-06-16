IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PA_BuyersPermsQueue') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_PA_BuyersPermsQueue (
  	RecordID int IDENTITY,
  	Node int NOT NULL,
 	UserGroups varchar(250) NOT NULL,
  	UserGroupsOld varchar(250) NOT NULL,
  	Right1 int NOT NULL,
  	Right2 int NOT NULL
	) ON [PRIMARY]')
END