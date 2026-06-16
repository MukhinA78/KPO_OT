BEGIN TRANSACTION;
	IF COL_LENGTH(OBJECT_ID('KPO_JOC_Users_Proxy','U'),'GroupID') IS NULL
	BEGIN
		ALTER TABLE [KPO_JOC_Users_Proxy] ADD [GroupID] [bigint] NULL
	END
	IF COL_LENGTH(OBJECT_ID('KPO_JOC_Users_Proxy','U'),'GroupName') IS NULL
	BEGIN
		ALTER TABLE [KPO_JOC_Users_Proxy] ADD [GroupName] [nvarchar](300) NULL
	END	
COMMIT;

update [KPO_JOC_Users_Proxy]
		/*need correct before transfering*/
		set [GroupID] = 4304257, [GroupName]= N'Astana Office : JOC Resolution : JOC Secretary'