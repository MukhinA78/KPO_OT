BEGIN TRANSACTION;
	select ID, NodeID, RuleID, eMail, cc, SingleSend, eTemplateID, eTemplateBody, Subject, CAST(l.Date as datetime) Date into #temp0001 from [KPONotificationsSent] l;
	delete from [KPONotificationsSent];
	SET IDENTITY_INSERT [KPONotificationsSent] ON;
	/*change for iplemented system*/
	ALTER TABLE [KPONotificationsSent] DROP CONSTRAINT [DF__KPONotific__Date__7385F1B0]
	ALTER TABLE [KPONotificationsSent] ALTER COLUMN [Date] datetime;
	insert into [KPONotificationsSent] (ID, NodeID, RuleID, eMail, cc, SingleSend, eTemplateID, eTemplateBody, Subject, Date) select * from #temp0001;
	ALTER TABLE [KPONotificationsSent] ADD DEFAULT (getdate()) FOR [Date];
	ALTER TABLE [KPONotificationsSent] ALTER COLUMN [NodeID] bigint null;
	ALTER TABLE [KPONotificationsSent] ADD [WorkID] bigint null
	ALTER TABLE [KPONotificationsSent] ADD [SubWorkID] int null
	ALTER TABLE [KPONotificationsSent] ADD [TaskID] bigint null
	ALTER TABLE [KPONotificationsSent] ADD [UserID] bigint null;
	ALTER TABLE [KPONotificationsSent] ADD [ProxyID] bigint null;
	SET IDENTITY_INSERT [KPONotificationsSent] OFF;
	drop table #temp0001
COMMIT;  