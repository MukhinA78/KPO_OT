
GO
SET IDENTITY_INSERT [KPO_HR_E_DocumentTypes] ON 
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(0 AS Numeric(10, 0)), N'DEFAULT', N'Default Document Type', 1, 1, NULL)
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(817 AS Numeric(10, 0)), N'FOLDER', N'Folder Document Type', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(1691 AS Numeric(10, 0)), N'CV', N'CV', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(1692 AS Numeric(10, 0)), N'Vacancy', N'Vacancy/Job description', 0, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(1726 AS Numeric(10, 0)), N'R: Recruitment selection', N'Recruitment selection', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(1727 AS Numeric(10, 0)), N'R: HR Coordinator selection', N'HR Coordinator selection', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(1728 AS Numeric(10, 0)), N'R: Technical test', N'Technical test', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(1729 AS Numeric(10, 0)), N'R: English test', N'English test', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(1730 AS Numeric(10, 0)), N'R: HR interview', N'HR Interview Evaluation Form', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(1731 AS Numeric(10, 0)), N'R: Department interview', N'Department interview evaluation form', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(1732 AS Numeric(10, 0)), N'R: Correspondence', N'Recruitment Correspondence', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(2250 AS Numeric(10, 0)), N'Contract', N'Contract', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(34506 AS Numeric(10, 0)), N'PDR FORM A', N'Performance and Development Review', 0, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(35371 AS Numeric(10, 0)), N'PDR FORM B', N'Performance and Development Review', 0, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(42699 AS Numeric(10, 0)), N'R: New Employee Contractual Form', N'New Employee Contractual Form', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(43123 AS Numeric(10, 0)), N'R: Personal Data Form', N'Personal Data Form', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(43124 AS Numeric(10, 0)), N'R: Expense Form', N'Recruitment Expense Report Form', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(43125 AS Numeric(10, 0)), N'R: Memorandum', N'National Workforce Recruitment Memorandum Form', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(43126 AS Numeric(10, 0)), N'R: Career Letter', N'National Workforce Recruitment Form (Letter to Career)', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(55684 AS Numeric(10, 0)), N'PWA request', N'PWA insert/update is required', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(63021 AS Numeric(10, 0)), N'R: Line manager selection', N'Line manager selection', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(75566 AS Numeric(10, 0)), N'R: Internal Application Form', N'Internal Application Form', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(85650 AS Numeric(10, 0)), N'Template document', N'Template', 0, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(85729 AS Numeric(10, 0)), N'R: Contractual Changes Form', N'Contractual Changes Form', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(296421 AS Numeric(10, 0)), N'Students Application Form', N'Students Application Form', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(302208 AS Numeric(10, 0)), N'Employee Binder', N'Employee Binder', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number})')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(320784 AS Numeric(10, 0)), N'Organization chart', N'Organization chart', 0, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(462639 AS Numeric(10, 0)), N'ICDP', N'Individual Career Development Plan', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(579168 AS Numeric(10, 0)), N'Position', N'Position in organization chart', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(907830 AS Numeric(10, 0)), N'Job Description', N'Job Description of Position (for HR Organization only)', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(907834 AS Numeric(10, 0)), N'Training and Development Plan', N'Training and Development Plan', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(967334 AS Numeric(10, 0)), N'Nationalization link', N'Nationalization link', 0, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(1046895 AS Numeric(10, 0)), N'Gap Analysis', N'Gap Analysis', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(1288992 AS Numeric(10, 0)), N'Training Activities Cost Analysis', N'Training Activities Cost Analysis', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(1302330 AS Numeric(10, 0)), N'PDR', N'Performance and Development Review', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(1451062 AS Numeric(10, 0)), N'R: Expatriates Appointment Form', N'Expatriates Appointment Form', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(1500318 AS Numeric(10, 0)), N'R: CAF', N'Candidate Assessment Form', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(1500382 AS Numeric(10, 0)), N'Committee Appointment Letter', N'Committee Appointment Letter', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(1507993 AS Numeric(10, 0)), N'CV_EXP', N'CV for expatriates', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(1594080 AS Numeric(10, 0)), N'R: EXP selection', N'HR expatriates selection', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(2178535 AS Numeric(10, 0)), N'Passport/ID Card', N'Passport/ID Card', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(2178536 AS Numeric(10, 0)), N'Contract Termination letter', N'Contract Termination letter', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(2178537 AS Numeric(10, 0)), N'Diploma', N'Diploma', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(2178538 AS Numeric(10, 0)), N'Contract extension', N'Contract extension', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(2178539 AS Numeric(10, 0)), N'Supplier change', N'Supplier change', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(3629519 AS Numeric(10, 0)), N'Notification', N'Notification', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(3658064 AS Numeric(10, 0)), N'Address Reference', N'Address Reference', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(6288476 AS Numeric(10, 0)), N'Timesheet', N'Timesheet', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(8570170 AS Numeric(10, 0)), N'Job Description Signed', N'Job Description Signed by Employee', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(8925360 AS Numeric(10, 0)), N'Timesheet (Updated)', N'Timesheet (Updated)', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000001 AS Numeric(10, 0)), N'Application for Accommodation', N'Application for Accommodation', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000002 AS Numeric(10, 0)), N'Application for AFILC', N'Application for Allowance for Improvement Living Conditions', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000003 AS Numeric(10, 0)), N'Application for Early Retirement', N'Final Questionnaire of Discharged Employee', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000004 AS Numeric(10, 0)), N'Application for Termination', N'Application for Termination', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000005 AS Numeric(10, 0)), N'Application for Travel Allowance', N'Application for Travel Allowance', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000006 AS Numeric(10, 0)), N'Application for Travel Services', N'Application for Travel Services', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000007 AS Numeric(10, 0)), N'Certificate', N'Certificate', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000008 AS Numeric(10, 0)), N'CPD', N'Connected Persons Declaration', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000009 AS Numeric(10, 0)), N'Department Memorandum', N'Memorandum from Department (Internal Changes)', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000010 AS Numeric(10, 0)), N'EmCom Memo', N'Employment Committee Memorandum', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000011 AS Numeric(10, 0)), N'Employee Contractual Memorandum', N'Memorandum to Admin Section/Agency', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000012 AS Numeric(10, 0)), N'ER Confirmation ', N'Employee Relations Confirmation', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000013 AS Numeric(10, 0)), N'Exit Clearance Form', N'Exit Clearance Form', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000014 AS Numeric(10, 0)), N'Final Agreement on Job Rotation', N'Final Agreement on Job Rotation', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000015 AS Numeric(10, 0)), N'Final Questionnaire', N'Final Questionnaire', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000016 AS Numeric(10, 0)), N'HR BP Admin Confirmation', N'HR BP Admin Confirmation', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000017 AS Numeric(10, 0)), N'HSE Violations (Drivers)', N'HSE Violations for Drivers', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000018 AS Numeric(10, 0)), N'Induction List', N'Induction Listn', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000019 AS Numeric(10, 0)), N'Job Offer / Proposal', N'Job Offer / Proposal', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000020 AS Numeric(10, 0)), N'JPRF', N'Job Posting Request Form', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000021 AS Numeric(10, 0)), N'Kazakh Test', N'Kazakh Test', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000022 AS Numeric(10, 0)), N'Labour Book', N'Labour Book', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000023 AS Numeric(10, 0)), N'Psychometric Test', N'Psychometric Test', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000024 AS Numeric(10, 0)), N'Refusal of Benefits', N'Refusal of Benefits (Travel, Accommodation)', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000025 AS Numeric(10, 0)), N'Secondment Letter', N'Secondment Letter', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000026 AS Numeric(10, 0)), N'Training Agreement', N'Training Agreement', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000027 AS Numeric(10, 0)), N'Unfit Memorandum', N'Unfit Memorandum', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000028 AS Numeric(10, 0)), N'Work Permission', N'Work Permission', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000029 AS Numeric(10, 0)), N'Student Transcript', N'Student Transcript', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000030 AS Numeric(10, 0)), N'Student Report', N'Student Report', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000031 AS Numeric(10, 0)), N'Student Department Evaluation', N'Student Department Evaluation', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000032 AS Numeric(10, 0)), N'Student Characteristic', N'Student Characteristic', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000033 AS Numeric(10, 0)), N'Student Memorandum', N'Student Memorandum', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000034 AS Numeric(10, 0)), N'HSE Assessment', N'HSE Assessment', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000035 AS Numeric(10, 0)), N'Job Offer Acceptance', N'Job Offer Acceptance', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000036 AS Numeric(10, 0)), N'Job Offer Refusal', N'Job Offer Refusal', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000037 AS Numeric(10, 0)), N'Dow Jones', N'Dow Jones', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000038 AS Numeric(10, 0)), N'Education/Work Experience Confirmation', N'Education/Work Experience Confirmation', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000039 AS Numeric(10, 0)), N'PA - Add Personnel Data', N'Add Personnel Data', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000040 AS Numeric(10, 0)), N'PA - Additional Payment', N'Additional Payment', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000041 AS Numeric(10, 0)), N'PA - Additional Vacation', N'Additional Vacation', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000042 AS Numeric(10, 0)), N'PA - Annual Vacation', N'Annual Vacation', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000043 AS Numeric(10, 0)), N'PA - Birth Certificate (Child)', N'Birth certificate of child', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000044 AS Numeric(10, 0)), N'PA - Business Trip', N'Business Trip', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000045 AS Numeric(10, 0)), N'PA - Cancellation Feeding Time', N'Cancellation Feeding Time', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000046 AS Numeric(10, 0)), N'PA - Disciplinary Action', N'Disciplinary Action', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000047 AS Numeric(10, 0)), N'PA - Dismissal', N'Dismissal', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000048 AS Numeric(10, 0)), N'PA - Employment Agreement Change', N'Employment Agreement Change', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000049 AS Numeric(10, 0)), N'PA - Feeding Time', N'Feeding Time', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000050 AS Numeric(10, 0)), N'PA - Hiring (Local Agency > DE)', N'Hiring (Local Agency > DE)', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000051 AS Numeric(10, 0)), N'PA - Hiring/Transfer Applicant Data', N'Hiring/Transfer Applicant Data', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000052 AS Numeric(10, 0)), N'PA - Memorandum SAP', N'Memorandum SAP', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000053 AS Numeric(10, 0)), N'PA - MOPC (OPPV)', N'MOPC (OPPV)', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000054 AS Numeric(10, 0)), N'PA - Organizational Reassignment', N'Organizational Reassignment', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000055 AS Numeric(10, 0)), N'PA - Permanent Transfer', N'Permanent Transfer', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000056 AS Numeric(10, 0)), N'PA - Planned Vacation Move', N'Planned Vacation Move', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000057 AS Numeric(10, 0)), N'PA - Planned Working Time', N'Planned Working Time', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000058 AS Numeric(10, 0)), N'PA - Recall From Vacation', N'Recall from Vacation', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000059 AS Numeric(10, 0)), N'PA - Re-entry Into Company', N'Re-entry Into Company', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000060 AS Numeric(10, 0)), N'PA - Return From Unpaid Leave', N'Return from Unpaid Leave', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000061 AS Numeric(10, 0)), N'PA - Set Vacation Days', N'Set Vacation Days', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000062 AS Numeric(10, 0)), N'PA - Social Vacation', N'Social Vacation', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000063 AS Numeric(10, 0)), N'PA - Temporary Transfer', N'Temporary Transfer', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000064 AS Numeric(10, 0)), N'PA - Termination', N'Termination', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000065 AS Numeric(10, 0)), N'PA - Termination/KPO Programme', N'Termination/KPO Programme', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000066 AS Numeric(10, 0)), N'PA - Termination/Others', N'Termination/Others', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000067 AS Numeric(10, 0)), N'PA - Training Agreement', N'Training Agreement', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000068 AS Numeric(10, 0)), N'PA - Vacation Extension', N'Vacation Extension', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000069 AS Numeric(10, 0)), N'Kazakh Visa', N'Kazakh Visa', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000070 AS Numeric(10, 0)), N'Registration for Expats', N'Registration for Expats', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000071 AS Numeric(10, 0)), N'Russian Visa', N'Russian Visa', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000072 AS Numeric(10, 0)), N'Schengen Visa', N'Schengen Visa', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000073 AS Numeric(10, 0)), N'Tax Registration Number', N'Tax Registration Number', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000074 AS Numeric(10, 0)), N'UK Visa', N'UK Visa', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000075 AS Numeric(10, 0)), N'PA - Award-Decorations', N'Award-Decorations', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000076 AS Numeric(10, 0)), N'Frontier Zone Pass', N'Frontier Zone Pass', 0, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000077 AS Numeric(10, 0)), N'Trainee Application Form', N'Trainee Application Form', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000078 AS Numeric(10, 0)), N'Trainee Department Evaluation', N'Trainee Department Evaluation', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000079 AS Numeric(10, 0)), N'Trainee Employment Agreement', N'Trainee Employment Agreement', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000080 AS Numeric(10, 0)), N'Trainee Labour Center Assignment', N'Trainee Labour Center Assignment', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000081 AS Numeric(10, 0)), N'Trainee Memorandum', N'Trainee Memorandum', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000082 AS Numeric(10, 0)), N'Trainee Order', N'Trainee Order', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000083 AS Numeric(10, 0)), N'Trainee Reference Letter', N'Trainee Reference Letter', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000084 AS Numeric(10, 0)), N'Trainee Report', N'Trainee Report', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000085 AS Numeric(10, 0)), N'Trainee Safety and Fire Protection Instruction', N'Trainee Safety and Fire Protection Instruction', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000086 AS Numeric(10, 0)), N'Trainee Termination Letter', N'Trainee Termination Letter', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000087 AS Numeric(10, 0)), N'Trainee Timesheet', N'Trainee Timesheet', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000088 AS Numeric(10, 0)), N'LOI for Kazakh Visa', N'Letter of Invitation for Kazakh Visa', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
INSERT [KPO_HR_E_DocumentTypes] ([Attr_RecordID], [Attr_Type], [Attr_Description], [showInAttr], [showInSearch], [Attr_NameTemplate]) VALUES (CAST(200000089 AS Numeric(10, 0)), N'LOI for Russian Visa', N'Letter of Invitation for Russian Visa', 1, 1, N'{Last Name} {First Name} {Patronymic} ({Category}-{Employee Number}) || {Document Type.Attr_Type} || {Official Document Number} || {Issue Date??Current Date}')
GO
SET IDENTITY_INSERT [KPO_HR_E_DocumentTypes] OFF
GO
ALTER TABLE [KPO_HR_E_DocumentTypes] ADD  DEFAULT ((1)) FOR [showInAttr]
GO
ALTER TABLE [KPO_HR_E_DocumentTypes] ADD  DEFAULT ((1)) FOR [showInSearch]
GO
