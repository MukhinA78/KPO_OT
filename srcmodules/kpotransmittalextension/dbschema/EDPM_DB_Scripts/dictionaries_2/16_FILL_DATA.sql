
-- 6. KPO_EDPM_SupplierDocumentCategoryCodes
DECLARE @tmp_KPO_EDPM_SupplierDocumentCategoryCodes TABLE(
	Attr_Code NVARCHAR(5), 
	Attr_Description NVARCHAR(100), 
	showInAttr int, 
	showInSearch int
)
INSERT @tmp_KPO_EDPM_SupplierDocumentCategoryCodes SELECT N'A01', N'SUPPLIER’S DRAWING & DATA CONTROL', 1, 1
INSERT @tmp_KPO_EDPM_SupplierDocumentCategoryCodes SELECT N'A02', N'FABRICATION/PRODUCTION SCHEDULE', 1, 1
INSERT @tmp_KPO_EDPM_SupplierDocumentCategoryCodes SELECT N'A03', N'SUB-ORDER SCHEDULE/COPIES SUB ORDERS', 1, 1
INSERT @tmp_KPO_EDPM_SupplierDocumentCategoryCodes SELECT N'A04', N'WEEKLY PROGRESS REPORT', 1, 1
INSERT @tmp_KPO_EDPM_SupplierDocumentCategoryCodes SELECT N'A05', N'CONTRACT SPECIFIC MANUFACTURING INSPECTION & TEST PLAN', 1, 1
INSERT @tmp_KPO_EDPM_SupplierDocumentCategoryCodes SELECT N'A06', N'CERTIFICATE OF APPROVAL', 1, 1
INSERT @tmp_KPO_EDPM_SupplierDocumentCategoryCodes SELECT N'A07', N'QUALITY MANUAL', 1, 1

MERGE INTO KPO_EDPM_SupplierDocumentCategoryCodes wt
	USING @tmp_KPO_EDPM_SupplierDocumentCategoryCodes t
	ON wt.Attr_Code = t.Attr_Code
	WHEN MATCHED THEN 
		UPDATE SET 
			wt.Attr_Description = t.Attr_Description,
			wt.showInAttr = t.showInAttr,
			wt.showInSearch = t.showInSearch
	WHEN NOT MATCHED THEN
		INSERT (Attr_Code, Attr_Description, showInAttr, showInSearch) 
		VALUES (t.Attr_Code, t.Attr_Description, t.showInAttr, t.showInSearch); 
