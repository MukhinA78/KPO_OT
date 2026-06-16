-- 1. KPO_EDPM_DocumentClasses
DECLARE @tmp_KPO_EDPM_DocumentClasses TABLE(
	Attr_Code NVARCHAR(5), 
	Attr_Description NVARCHAR(100), 
	showInAttr int, 
	showInSearch int
)
INSERT @tmp_KPO_EDPM_DocumentClasses SELECT N'KPO', N'KPO Documents', 1, 1
INSERT @tmp_KPO_EDPM_DocumentClasses SELECT N'ENG', N'Contractor Engineering Documents', 1, 1
INSERT @tmp_KPO_EDPM_DocumentClasses SELECT N'VEN', N'Vendor Documents', 1, 1

MERGE INTO KPO_EDPM_DocumentClasses wt
	USING @tmp_KPO_EDPM_DocumentClasses t
	ON wt.Attr_Code = t.Attr_Code
	WHEN MATCHED THEN 
		UPDATE SET 
			wt.Attr_Description = t.Attr_Description,
			wt.showInAttr = t.showInAttr,
			wt.showInSearch = t.showInSearch
	WHEN NOT MATCHED THEN
		INSERT (Attr_Code, Attr_Description, showInAttr, showInSearch) 
		VALUES (t.Attr_Code, t.Attr_Description, t.showInAttr, t.showInSearch);
		
-- 2. KPO_EDPM_EcmStatuses
DECLARE @tmp_KPO_EDPM_EcmStatuses TABLE(
	Attr_Code NVARCHAR(5), 
	Attr_Description NVARCHAR(100), 
	showInAttr int, 
	showInSearch int
)
INSERT @tmp_KPO_EDPM_EcmStatuses SELECT N'01', N'Placeholder', 1, 1
INSERT @tmp_KPO_EDPM_EcmStatuses SELECT N'02', N'Initial', 1, 1
INSERT @tmp_KPO_EDPM_EcmStatuses SELECT N'03', N'Current', 1, 1
INSERT @tmp_KPO_EDPM_EcmStatuses SELECT N'04', N'Final', 1, 1
INSERT @tmp_KPO_EDPM_EcmStatuses SELECT N'05', N'Cancelled/Void', 1, 1
INSERT @tmp_KPO_EDPM_EcmStatuses SELECT N'06', N'Superseded', 1, 1

MERGE INTO KPO_EDPM_EcmStatuses wt
	USING @tmp_KPO_EDPM_EcmStatuses t
	ON wt.Attr_Code = t.Attr_Code
	WHEN MATCHED THEN 
		UPDATE SET 
			wt.Attr_Description = t.Attr_Description,
			wt.showInAttr = t.showInAttr,
			wt.showInSearch = t.showInSearch
	WHEN NOT MATCHED THEN
		INSERT (Attr_Code, Attr_Description, showInAttr, showInSearch) 
		VALUES (t.Attr_Code, t.Attr_Description, t.showInAttr, t.showInSearch); 
		
-- 3. KPO_EDPM_RevisionNumbers
DECLARE @tmp_KPO_EDPM_RevisionNumbers TABLE(
	Attr_Code NVARCHAR(5), 
	Attr_Description NVARCHAR(100), 
	showInAttr int, 
	showInSearch int
)
INSERT @tmp_KPO_EDPM_RevisionNumbers SELECT N'00', N'-1', 1, 1
INSERT @tmp_KPO_EDPM_RevisionNumbers SELECT N'01', N'R1', 1, 1
INSERT @tmp_KPO_EDPM_RevisionNumbers SELECT N'02', N'R2', 1, 1
INSERT @tmp_KPO_EDPM_RevisionNumbers SELECT N'03', N'R3', 1, 1
INSERT @tmp_KPO_EDPM_RevisionNumbers SELECT N'04', N'R4', 1, 1
INSERT @tmp_KPO_EDPM_RevisionNumbers SELECT N'05', N'R5', 1, 1

MERGE INTO KPO_EDPM_RevisionNumbers wt
	USING @tmp_KPO_EDPM_RevisionNumbers t
	ON wt.Attr_Code = t.Attr_Code
	WHEN MATCHED THEN 
		UPDATE SET 
			wt.Attr_Description = t.Attr_Description,
			wt.showInAttr = t.showInAttr,
			wt.showInSearch = t.showInSearch
	WHEN NOT MATCHED THEN
		INSERT (Attr_Code, Attr_Description, showInAttr, showInSearch) 
		VALUES (t.Attr_Code, t.Attr_Description, t.showInAttr, t.showInSearch); 
		
-- 4. KPO_EDPM_IssueReasons
DECLARE @tmp_KPO_EDPM_IssueReasons TABLE(
	Attr_Code NVARCHAR(5), 
	Attr_Description NVARCHAR(100), 
	showInAttr int, 
	showInSearch int
)
INSERT @tmp_KPO_EDPM_IssueReasons SELECT N'IFRC', N'Issued for Review and Commenting', 1, 1
INSERT @tmp_KPO_EDPM_IssueReasons SELECT N'IFD', N'Issued for Design', 1, 1
INSERT @tmp_KPO_EDPM_IssueReasons SELECT N'IFC', N'Issued for Construction', 1, 1
INSERT @tmp_KPO_EDPM_IssueReasons SELECT N'IFA', N'Issued for Approval', 1, 1
INSERT @tmp_KPO_EDPM_IssueReasons SELECT N'IFI', N'Issued for Information', 1, 1

MERGE INTO KPO_EDPM_IssueReasons wt
	USING @tmp_KPO_EDPM_IssueReasons t
	ON wt.Attr_Code = t.Attr_Code
	WHEN MATCHED THEN 
		UPDATE SET 
			wt.Attr_Description = t.Attr_Description,
			wt.showInAttr = t.showInAttr,
			wt.showInSearch = t.showInSearch
	WHEN NOT MATCHED THEN
		INSERT (Attr_Code, Attr_Description, showInAttr, showInSearch) 
		VALUES (t.Attr_Code, t.Attr_Description, t.showInAttr, t.showInSearch); 
		
-- 5. KPO_EDPM_PurchaseOrders
DECLARE @tmp_KPO_EDPM_PurchaseOrders TABLE(
	Attr_Code NVARCHAR(12), 
	Attr_Contractor NVARCHAR(100), 
	showInAttr int, 
	showInSearch int
)
INSERT @tmp_KPO_EDPM_PurchaseOrders SELECT N'AP/D/16/0320', N'Caspy Engineering L.L.P.', 1, 1
INSERT @tmp_KPO_EDPM_PurchaseOrders SELECT N'AP/D/08/2717', N'Tecninco L.L.P.', 1, 1

MERGE INTO KPO_EDPM_PurchaseOrders wt
	USING @tmp_KPO_EDPM_PurchaseOrders t
	ON wt.Attr_Code = t.Attr_Code
	WHEN MATCHED THEN 
		UPDATE SET 
			wt.Attr_Contractor = t.Attr_Contractor,
			wt.showInAttr = t.showInAttr,
			wt.showInSearch = t.showInSearch
	WHEN NOT MATCHED THEN
		INSERT (Attr_Code, Attr_Contractor, showInAttr, showInSearch) 
		VALUES (t.Attr_Code, t.Attr_Contractor, t.showInAttr, t.showInSearch); 
		
-- 6. KPO_EDPM_ReturnCodes
DECLARE @tmp_KPO_EDPM_ReturnCodes TABLE(
	Attr_Code NVARCHAR(6), 
	Attr_Description NVARCHAR(100), 
	showInAttr int, 
	showInSearch int
)
INSERT @tmp_KPO_EDPM_ReturnCodes SELECT N'Code1', N'Work may proceed', 1, 1
INSERT @tmp_KPO_EDPM_ReturnCodes SELECT N'Code2', N'Revise and resubmit. Work may proceed - subject to incorporation of changes indicated', 1, 1
INSERT @tmp_KPO_EDPM_ReturnCodes SELECT N'Code3', N'Revise and resubmit. Work may not proceed', 1, 1
INSERT @tmp_KPO_EDPM_ReturnCodes SELECT N'Code4', N'Review not required. Work may proceed', 1, 1
INSERT @tmp_KPO_EDPM_ReturnCodes SELECT N'Code5', N'Cancelled/Superseded', 1, 1
INSERT @tmp_KPO_EDPM_ReturnCodes SELECT N'Code6', N'Work may proceed. Translation required', 1, 1

MERGE INTO KPO_EDPM_ReturnCodes wt
	USING @tmp_KPO_EDPM_ReturnCodes t
	ON wt.Attr_Code = t.Attr_Code
	WHEN MATCHED THEN 
		UPDATE SET 
			wt.Attr_Description = t.Attr_Description,
			wt.showInAttr = t.showInAttr,
			wt.showInSearch = t.showInSearch
	WHEN NOT MATCHED THEN
		INSERT (Attr_Code, Attr_Description, showInAttr, showInSearch) 
		VALUES (t.Attr_Code, t.Attr_Description, t.showInAttr, t.showInSearch); 
