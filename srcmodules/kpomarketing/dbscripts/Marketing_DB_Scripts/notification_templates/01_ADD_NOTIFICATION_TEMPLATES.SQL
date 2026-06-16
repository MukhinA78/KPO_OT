delete from [dbo].[SSEmailTemplates] where [TemplateID] in ('ReconciliationActApprove', 'DAAFinalUGCActsApproval', 'SalesInvoiceTaskAssigned', 
'MemoCustPayTaskAssigned', 'RepBankCardRepApproval', 'MemoPrepaymentApproval', 'SendSalesInvoice', 'MemoAboutSendToFin', 'SalesInvoiceSetAttrError', 
'DAAActSetAttrError', 'CdtsIntegrationError', 'MemoPrePayTaskAssigned', 'CustCardReportFinish', 'ReconcilActFinish', 'MemCustPayAboutFinish', 'DAAFinished')

INSERT INTO [dbo].[SSEmailTemplates] ([TemplateID],[Name],[Subject],[Message]) 
VALUES ( N'DAAFinalUGCActsApproval', N'DAA final UGC Acts Approval', N'%FORM.DAA Acts Form.Current  act number%  act of acceptance process task is assigned to you',
N'<h1>Approval of Acts of Acceptance process</h1>
<div>Dear Colleagues,</div>
<div>%FORM.DAA Acts Form.Current  act number% act of acceptance process task is assigned to you.</div>
<div>Subject: %FORM.DAA Acts Form.Subject% </div>
<div>Buyer Name: %FORM.DAA Acts Form.Contract.Contractor Name Eng% </div>
<div>Contract Number: %FORM.DAA Acts Form.Contract.Contract Number% </div>
<div>Delivery month: %FORM.DAA Acts Form.Date of Acceptance.Month Eng%</div>
<div>Workflow comments: %Comments% </div>
<div>To go to the task, click on the link below: </div>
<div>%TaskLinkSmartUI%</div>
<div>Thank you. </div>')

INSERT INTO [dbo].[SSEmailTemplates] ([TemplateID],[Name],[Subject],[Message]) 
VALUES ( N'ReconciliationActApprove', N'Reconciliation Act Approval', N'Reconciliation Act for Marketing Customs Payments process task is assigned to you',
N'<h1>Reconciliation act for marketing customs payments for %FORM.Reconciliation Act on Export Customs Payments vs Taxpayers Cabinet Salyk Form.Reconciliation Period% process</h1>  
<div>Dear Colleagues,</div>  
<div>Reconciliation Act process task is assigned to you.</div>  
<div>Reconciliation Period: %FORM.Reconciliation Act on Export Customs Payments vs Taxpayers Cabinet Salyk Form.Reconciliation Period% </div>  
<div>Workflow comments: %Comments% </div> 
<div>Performer group: %WF.Performer group% </div> 
<div>Action: %WF.Action% </div>  
<div>To go to the task, click on the link below:</div>  <div>%TaskLinkSmartUI%</div>  
<div>Thank you. </div>')

INSERT INTO [dbo].[SSEmailTemplates] ([TemplateID],[Name],[Subject],[Message]) 
VALUES ( N'MemoCustPayTaskAssigned', N'Memorandum for Marketing Customs Payments Assigned', N'%FORM.Memorandum for Export Customs Payments Form.Memo Number% memo process task is assigned to you',
N'<h1>Memorandum for Marketing Customs Payments for %FORM.Memorandum for Export Customs Payments Form.Delivery Period.Month% %FORM.Memorandum for Export Customs Payments Form.Delivery Period.Year% process</h1>
<div>Dear Colleagues,</div>
<div>%FORM.Memorandum for Export Customs Payments Form.Memo Number% memo process task is assigned to you.</div>
<div>Memo Subject: %FORM.Memorandum for Export Customs Payments Form.Subject%</div>
<div>Period: %FORM.Memorandum for Export Customs Payments Form.Memo Date%</div>
<div>Payment Due Date: %FORM.Memorandum for Export Customs Payments Form.Payment Due Date%</div>
<div>Workflow comments: %Comments% </div>
<div>Performer group: %WF.Performer group% </div> 
<div>Action: %WF.Action% </div>  
<div>To go to the task, click on the link below:</div>
<div>%TaskLinkSmartUI%</div>
<div>Thank you. </div>')

INSERT INTO [dbo].[SSEmailTemplates] ([TemplateID],[Name],[Subject],[Message]) 
VALUES ( N'SalesInvoiceTaskAssigned', N'Approval of Sales Invoices Task Assigned', N'Approval of Sales Invoices process task is assigned to you',
N'<h1>Approval of Sales Invoices process</h1>  
<div>Dear Colleagues,</div>  
<div>Approval of Sales Invoices process task is assigned to you.</div>  
<div>Document Name: %FORM.Sales Invoice Form.Document Name%</div>  
<div>Invoice Number: %FORM.Sales Invoice Form.No%</div>  
<div>Workflow comments: %Comments% </div>  
<div>To go to the task, click on the link below:</div>  <div>%TaskLinkSmartUI%</div>  
<div>Due Date: %FORM.Sales Invoice Form.Payment Due Date%</div>   
<div>Thank you. </div>')

INSERT INTO [dbo].[SSEmailTemplates] ([TemplateID],[Name],[Subject],[Message]) 
VALUES ( N'RepBankCardRepApproval', N'Marketing Customs Card Report Approval', N'Marketing Customs Card Report process task is assigned to you',
N'<h1>Marketing Customs Card Report for %FORM.Export Customs Reps Bank Card Report Form.From Date% - %FORM.Export Customs Reps Bank Card Report Form.To Date% process</h1>
<div>Dear Colleagues,</div>
<div>Marketing Customs Card Report process task is assigned to you.</div>
<div>Reporting Period: %FORM.Export Customs Reps Bank Card Report Form.From Date% - %FORM.Export Customs Reps Bank Card Report Form.To Date%</div>
<div>Contractor Names: %FORM.Export Customs Reps Bank Card Report Form.Contractor%</div>
<div>Workflow comments: %Comments% </div>
<div>Performer group: %WF.Performer group% </div> 
<div>Action: %WF.Action% </div>  
<div>To go to the task, click on the link below:</div>
<div>%TaskLinkSmartUI%</div>
<div>Thank you</div>')

INSERT INTO [dbo].[SSEmailTemplates] ([TemplateID],[Name],[Subject],[Message]) 
VALUES ( N'MemoPrepaymentApproval', N'Approval of memorandum for payment', N'%Memo Number% memo process task is assigned to you',
N'<h1>Approval of memorandum for payment</h1>
<div>Dear Colleagues,</div>
<div>%Memo Number% memo process task is assigned to you.</div>
<div>Contractor name:</div>
<div>Contract Number: %Contract Number%</div>
<div>Invoice Date and Number: %Invoice Date% - %Invoice Number%</div>
<div>Workflow comments: %Comments% </div>
<div>To go to the task, click on the link below:</div>
<div>%TaskLinkSmartUI%</div>
<div>Due Date: %Due Date%</div>
<div>Thank you</div>')

INSERT INTO [dbo].[SSEmailTemplates] ([TemplateID],[Name],[Subject],[Message]) 
VALUES ( N'SendSalesInvoice', N'Send notification with signed invoice', N'Marketing Invoice %FORM.Sales Invoice Form.No% from %FORM.Sales Invoice Form.Date% signed',
N'<div>Dear Colleagues,</div>  
<div>Please, find the attached signed invoice %FORM.Sales Invoice Form.No% from %FORM.Sales Invoice Form.Date%</div>  
<div>Payment Due Date: %FORM.Sales Invoice Form.Payment Due Date%</div>  
<div>Thank you.</div>')

INSERT INTO [dbo].[SSEmailTemplates] ([TemplateID],[Name],[Subject],[Message]) 
VALUES ( N'MemoAboutSendToFin', N'Notification about to asign memo task for finance', 
N'Memorandum for Marketing Customs Payments with number %FORM.Memorandum for Export Customs Payments Form.Memo Number% sent to Finance Controller for approve.',
N'<div>Dear Colleagues,</div>
<div>Memorandum for Marketing Customs Payments with number %FORM.Memorandum for Export Customs Payments Form.Memo Number% sent to Finance Controller for approve.</div>
<div>Direction: %FORM.Memorandum for Export Customs Payments Form.Subject%</div>
<div>Period: %FORM.Memorandum for Export Customs Payments Form.Delivery Period.Month% %FORM.Memorandum for Export Customs Payments Form.Delivery Period.Year%</div>
<div>Sum Contractor 1: %FORM.Memorandum for Export Customs Payments Form.Sum Contractor 1%</div>
<div>Sum Contractor 2: %FORM.Memorandum for Export Customs Payments Form.Sum Contractor 2%</div>
<div>Thank you. </div>')

INSERT INTO [dbo].[SSEmailTemplates] ([TemplateID],[Name],[Subject],[Message]) 
VALUES ( N'SalesInvoiceSetAttrError', N'Not all attributes Sales Invoice updated', 
N'CDTS Integration: not all attributes Sales Invoice updated.',
N'<div>Dear Colleagues,</div>
<div>CDTS Integration: not all attributes Sales Invoice updated (%CDTS_Info%).</div>
<div>Failed to update attributes:<ul>%Not_Updated_Attr%</ul></div>
<div>To go to the workspace, click on the link below:</div>
<div>%Node_Link%</div>
<div>Thank you. </div>')

INSERT INTO [dbo].[SSEmailTemplates] ([TemplateID],[Name],[Subject],[Message]) 
VALUES ( N'DAAActSetAttrError', N'Not all attributes Acts Of Acceptance updated', 
N'CDTS Integration: not all attributes Acts Of Acceptance updated.',
N'<div>Dear Colleagues,</div>
<div>CDTS Integration: not all attributes Acts Of Acceptance updated (%CDTS_Info%).</div>
<div>Failed to update attributes:<ul>%Not_Updated_Attr%</ul></div>
<div>To go to the workspace, click on the link below:</div>
<div>%Node_Link%</div>
<div>Thank you. </div>')

INSERT INTO [dbo].[SSEmailTemplates] ([TemplateID],[Name],[Subject],[Message]) 
VALUES ( N'CdtsIntegrationError', N'Error CDTS integration', 
N'Error CDTS integration.',
N'<div>Dear Colleagues,</div>
<div>CDTS Integration has errors.</div>
<div>For details watch information in DATABASE (table CDTS_Integration, column ErrorMessage).</div>
<div>Thank you. </div>')

INSERT INTO [dbo].[SSEmailTemplates] ([TemplateID],[Name],[Subject],[Message]) 
VALUES ( N'MemoPrePayTaskAssigned', N'Memo for Payment Task Assigned', 
N'Memorandum for Payment: %FORM.Memorandum for Prepayment Form.Memo Number% process task is assigned to you',
N'<h1>Memorandum for Payment %FORM.Memorandum for Prepayment Form.Memo Number% from %FORM.Memorandum for Prepayment Form.Memo Date% process</h1>
<div>Dear Colleagues,</div>
<div>%FORM.Memorandum for Prepayment Form.Memo Number% memo process task is assigned to you.</div>
<div>Period: %FORM.Memorandum for Prepayment Form.Payment period%</div>
<div>Payment Due Date: %FORM.Memorandum for Prepayment Form.Payment Due Date%</div>
<div>Workflow comments: %Comments%</div>
<div>To go to the task, click on the link below:</div>
<div>%TaskLinkSmartUI%</div>
<div>Thank you. </div>')

INSERT INTO [dbo].[SSEmailTemplates] ([TemplateID],[Name],[Subject],[Message]) 
VALUES ( N'CustCardReportFinish', N'Notification Marketing Customs Card Report', 
N'Marketing Customs Card Report # %FORM.Export Customs Reps Bank Card Report Form.Report number% is done',
N'<div>Dear Colleagues,</div>
<div>Marketing Customs Card Report # %FORM.Export Customs Reps Bank Card Report Form.Report number% has been posted by Finance AP and archived in ECM.</div>
<div>Direction: %FORM.Export Customs Reps Bank Card Report Form.Destination%</div>
<div>Period: %FORM.Export Customs Reps Bank Card Report Form.From Date%-%FORM.Export Customs Reps Bank Card Report Form.To Date%</div>
<div>%Node_Link%</div>')

INSERT INTO [dbo].[SSEmailTemplates] ([TemplateID],[Name],[Subject],[Message]) 
VALUES ( N'ReconcilActFinish', N'Notification finish Reconciliation Act', 
N'Reconciliation Act %FORM.Reconciliation Act on Export Customs Payments vs Taxpayers Cabinet Salyk Form.Reconciliation Period% %WF.Year% is signed.',
N'<div>Dear Colleagues,</div>
<div>Reconciliation Act %FORM.Reconciliation Act on Export Customs Payments vs Taxpayers Cabinet Salyk Form.Reconciliation Period% %WF.Year% is signed.</div>
<div>%Node_Link%</div>')

INSERT INTO [dbo].[SSEmailTemplates] ([TemplateID],[Name],[Subject],[Message]) 
VALUES ( N'MemCustPayAboutFinish', N'Notification finish Memo for Customs Payments', 
N'Memo for Marketing Customs Payments # %FORM.Memorandum for Export Customs Payments Form.Memo Number% is done',
N'<div>Dear Colleagues,</div>
<div>Memo for Marketing Customs Payments # %FORM.Memorandum for Export Customs Payments Form.Memo Number% has been signed and processed by MBS Cost Control.</div>
<div>%Node_Link%</div>')

INSERT INTO [dbo].[SSEmailTemplates] ([TemplateID],[Name],[Subject],[Message]) 
VALUES ( N'DAAFinished', N'Notification finish Marketing DAA', 
N'DAA # %FORM.DAA Acts Form.Current  act number% is signed',
N'<div>Dear Colleagues,</div>
<div>DAA # %FORM.DAA Acts Form.Current  act number% has been signed.</div>
<div>%Node_Link%</div>')

