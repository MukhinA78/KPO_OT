BEGIN TRANSACTION;  
	select ID, NodeID, RuleID, eMail, cc, SingleSend, eTemplateID, eTemplateBody, Subject, CAST(l.Date as datetime) Date into #temp001 from [KPONotificationsSentLog] l;
	delete from [KPONotificationsSentLog];
	SET IDENTITY_INSERT [KPONotificationsSentLog] ON;
	/*change for iplemented system*/
	ALTER TABLE [KPONotificationsSentLog] DROP CONSTRAINT [DF__KPONotific__Date__14E6E57B]
	ALTER TABLE [KPONotificationsSentLog] ALTER COLUMN [Date] datetime;
	insert into [KPONotificationsSentLog] (ID, NodeID, RuleID, eMail, cc, SingleSend, eTemplateID, eTemplateBody, Subject, Date) select * from #temp001;
	ALTER TABLE [KPONotificationsSentLog] ADD  DEFAULT (getdate()) FOR [Date]
	ALTER TABLE [KPONotificationsSentLog] ADD [MapID] bigint NULL;
	ALTER TABLE [KPONotificationsSentLog] ADD [StepID] int NULL;
	SET IDENTITY_INSERT [KPONotificationsSentLog] OFF;
	drop table #temp001
COMMIT;