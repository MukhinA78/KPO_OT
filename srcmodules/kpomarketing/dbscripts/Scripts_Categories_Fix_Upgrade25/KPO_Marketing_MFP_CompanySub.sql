-- 1) rename
EXEC sp_rename 'dbo.KPO_Marketing_MFP_CompanySub', 'KPO_Marketing_MFP_CompanySub_Core';

-- 2) create view
IF OBJECT_ID('dbo.KPO_Marketing_MFP_CompanySub', 'V') IS NOT NULL
    DROP VIEW dbo.KPO_Marketing_MFP_CompanySub;
GO

CREATE VIEW dbo.KPO_Marketing_MFP_CompanySub AS
SELECT
    Attr_RecordID,
    Attr_CompanyNameEng,
    Attr_CompanyNameRus,
    Attr_ContractId,
    CONVERT(varchar(10), Attr_ContractDate, 23) AS Attr_ContractDate, -- YYYY-MM-DD
    showInAttr,
    showInSearch
FROM dbo.KPO_Marketing_MFP_CompanySub_Core;
GO

-- 3) replace in PMEDocs_DictionariesList
UPDATE dbo.PMEDocs_DictionariesList
SET TableName = 'KPO_Marketing_MFP_CompanySub_Core'
WHERE TableName = 'KPO_Marketing_MFP_CompanySub';
GO
