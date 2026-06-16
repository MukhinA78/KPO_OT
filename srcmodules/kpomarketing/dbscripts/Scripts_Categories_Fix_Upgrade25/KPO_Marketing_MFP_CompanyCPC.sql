-- 1) rename
EXEC sp_rename 'dbo.KPO_Marketing_MFP_CompanyCPC', 'KPO_Marketing_MFP_CompanyCPC_Core';

-- 2) create view
IF OBJECT_ID('dbo.KPO_Marketing_MFP_CompanyCPC', 'V') IS NOT NULL
    DROP VIEW KPO_Marketing_MFP_CompanyCPC;
GO

CREATE VIEW dbo.KPO_Marketing_MFP_CompanyCPC AS
SELECT
    Attr_RecordID,
    Attr_CompanyNameEng,
    Attr_CompanyNameRus,
    Attr_ContractId,
    CONVERT(varchar(10), Attr_ContractDate, 23) AS Attr_ContractDate, 
    showInAttr,
    showInSearch
FROM dbo.KPO_Marketing_MFP_CompanyCPC_Core;
GO

-- 3) replace in PMEDocs_DictionariesList
UPDATE dbo.PMEDocs_DictionariesList
SET TableName = 'KPO_Marketing_MFP_CompanyCPC_Core'
WHERE TableName = 'KPO_Marketing_MFP_CompanyCPC';
GO
