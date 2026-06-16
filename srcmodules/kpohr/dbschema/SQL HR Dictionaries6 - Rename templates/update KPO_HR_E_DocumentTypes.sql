UPDATE KPO_HR_E_DocumentTypes 
SET Attr_NameTemplate = REPLACE(Attr_NameTemplate, N'||', N'|')
WHERE Attr_NameTemplate IS NOT NULL