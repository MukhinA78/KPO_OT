
-- 6. KPO_EDPM_DocumentCategoryLetters
DECLARE @tmp_KPO_EDPM_DocumentCategoryLetters TABLE(
	Attr_Code NVARCHAR(5), 
	Attr_Description NVARCHAR(100), 
	showInAttr int, 
	showInSearch int
)
INSERT @tmp_KPO_EDPM_DocumentCategoryLetters SELECT N'A', N'Control Documents', 1, 1
INSERT @tmp_KPO_EDPM_DocumentCategoryLetters SELECT N'B', N'General Arrangements', 1, 1
INSERT @tmp_KPO_EDPM_DocumentCategoryLetters SELECT N'C', N'Process Schematics', 1, 1
INSERT @tmp_KPO_EDPM_DocumentCategoryLetters SELECT N'D', N'Data Sheets', 1, 1
INSERT @tmp_KPO_EDPM_DocumentCategoryLetters SELECT N'E', N'Calculations', 1, 1
INSERT @tmp_KPO_EDPM_DocumentCategoryLetters SELECT N'F', N'Detailed Mechanical Documents', 1, 1
INSERT @tmp_KPO_EDPM_DocumentCategoryLetters SELECT N'G', N'Detailed Instrument Documents', 1, 1
INSERT @tmp_KPO_EDPM_DocumentCategoryLetters SELECT N'H', N'Detailed Electrical Documents', 1, 1
INSERT @tmp_KPO_EDPM_DocumentCategoryLetters SELECT N'J', N'Manufacturing Procedures', 1, 1
INSERT @tmp_KPO_EDPM_DocumentCategoryLetters SELECT N'K', N'Test Procedures', 1, 1
INSERT @tmp_KPO_EDPM_DocumentCategoryLetters SELECT N'L', N'Certification', 1, 1
INSERT @tmp_KPO_EDPM_DocumentCategoryLetters SELECT N'M', N'Handling and Site Installation', 1, 1
INSERT @tmp_KPO_EDPM_DocumentCategoryLetters SELECT N'N', N'Operating Instructions', 1, 1
INSERT @tmp_KPO_EDPM_DocumentCategoryLetters SELECT N'P', N'Civil Engineering', 1, 1

MERGE INTO KPO_EDPM_DocumentCategoryLetters wt
	USING @tmp_KPO_EDPM_DocumentCategoryLetters t
	ON wt.Attr_Code = t.Attr_Code
	WHEN MATCHED THEN 
		UPDATE SET 
			wt.Attr_Description = t.Attr_Description,
			wt.showInAttr = t.showInAttr,
			wt.showInSearch = t.showInSearch
	WHEN NOT MATCHED THEN
		INSERT (Attr_Code, Attr_Description, showInAttr, showInSearch) 
		VALUES (t.Attr_Code, t.Attr_Description, t.showInAttr, t.showInSearch); 
