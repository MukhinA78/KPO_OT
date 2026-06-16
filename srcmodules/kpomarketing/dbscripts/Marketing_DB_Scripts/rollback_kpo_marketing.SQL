begin transaction;

delete from [dbo].[SSEmailTemplates] where [TemplateID] in ('ReconciliationActApprove', 'DAAFinalUGCActsApproval', 'SalesInvoiceTaskAssigned', 
'MemoCustPayTaskAssigned', 'RepBankCardRepApproval', 'MemoPrepaymentApproval', 'SendSalesInvoice', 'MemoAboutSendToFin', 'SalesInvoiceSetAttrError', 
'DAAActSetAttrError', 'CdtsIntegrationError', 'MemoPrePayTaskAssigned', 'CustCardReportFinish', 'ReconcilActFinish', 'MemCustPayAboutFinish', 'DAAFinished');

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_ECP_Period]') AND type in (N'U')) drop table KPO_Marketing_ECP_Period;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_ECP_Sender]') AND type in (N'U')) drop table KPO_Marketing_ECP_Sender;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_ECP_Receiver]') AND type in (N'U')) drop table KPO_Marketing_ECP_Receiver;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_AOA_ContractNumber]') AND type in (N'U')) drop table KPO_Marketing_AOA_ContractNumber;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_AOA_Contractor]') AND type in (N'U')) drop table KPO_Marketing_AOA_Contractor;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_AOA_PowerOfAttorney]') AND type in (N'U')) drop table KPO_Marketing_AOA_PowerOfAttorney;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_ActsPeriod]') AND type in (N'U')) drop table KPO_Marketing_ActsPeriod;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_CS_Company]') AND type in (N'U')) drop table KPO_Marketing_CS_Company;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_SI_Company]') AND type in (N'U')) drop table KPO_Marketing_SI_Company;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_MFP_Copy]') AND type in (N'U')) drop table KPO_Marketing_MFP_Copy;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_SI_Direction]') AND type in (N'U')) drop table KPO_Marketing_SI_Direction;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_ECP_Copy]') AND type in (N'U')) drop table KPO_Marketing_ECP_Copy;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_MFP_CompanyCPC]') AND type in (N'U')) drop table KPO_Marketing_MFP_CompanyCPC;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_MFP_CompanySub]') AND type in (N'U')) drop table KPO_Marketing_MFP_CompanySub;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_MFP_Sender]') AND type in (N'U')) drop table KPO_Marketing_MFP_Sender;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_MFP_Receiver]') AND type in (N'U')) drop table KPO_Marketing_MFP_Receiver;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_Quarter]') AND type in (N'U')) drop table KPO_Marketing_Quarter;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_AOA_Decade]') AND type in (N'U')) drop table KPO_Marketing_AOA_Decade;

DECLARE @Tmp TABLE(TableName nvarchar(256))		
INSERT @Tmp (TableName) values (N'KPO_Marketing_ECP_Period')
INSERT @Tmp (TableName) values (N'KPO_Marketing_ECP_Sender')
INSERT @Tmp (TableName) values (N'KPO_Marketing_ECP_Receiver')
INSERT @Tmp (TableName) values (N'KPO_Marketing_AOA_ContractNumber')
INSERT @Tmp (TableName) values (N'KPO_Marketing_AOA_Contractor')
INSERT @Tmp (TableName) values (N'KPO_Marketing_AOA_PowerOfAttorney')
INSERT @Tmp (TableName) values (N'KPO_Marketing_ActsPeriod')
INSERT @Tmp (TableName) values (N'KPO_Marketing_CS_Company')
INSERT @Tmp (TableName) values (N'KPO_Marketing_SI_Company')
INSERT @Tmp (TableName) values (N'KPO_Marketing_MFP_Copy')
INSERT @Tmp (TableName) values (N'KPO_Marketing_SI_Direction')
INSERT @Tmp (TableName) values (N'KPO_Marketing_ECP_Copy')
INSERT @Tmp (TableName) values (N'KPO_Marketing_MFP_CompanyCPC')
INSERT @Tmp (TableName) values (N'KPO_Marketing_MFP_CompanySub')
INSERT @Tmp (TableName) values (N'KPO_Marketing_MFP_Sender')
INSERT @Tmp (TableName) values (N'KPO_Marketing_MFP_Receiver')
INSERT @Tmp (TableName) values (N'KPO_Marketing_Quarter')
INSERT @Tmp (TableName) values (N'KPO_Marketing_AOA_Decade')

delete from PMEDocs_AttrNames
where ID in 
(select ID from PMEDocs_DictionariesAttrs where DictId in 
	(select t.ID FROM PMEDocs_DictionariesList t WHERE t.TableName in 
		(select TableName from @Tmp)
	)
);

delete from PMEDocs_DictionariesAttrs where DictId in 
	(select t.ID FROM PMEDocs_DictionariesList t WHERE t.TableName in 
		(select TableName from @Tmp)
	);

delete from PMEDocs_DictNames where ID in 
(select t.ID FROM PMEDocs_DictionariesList t WHERE t.TableName in 
		(select TableName from @Tmp)
);

delete  from [dbo].PMEDocs_DictionariesList where [TableName] in (select TableName from @Tmp);

delete from DocXRefTyp WHERE DocXRefTyp = 'MARKETING_DOCUMENT' or DocXRefTyp = 'DOCUMENT_MARKETING';

commit transaction;