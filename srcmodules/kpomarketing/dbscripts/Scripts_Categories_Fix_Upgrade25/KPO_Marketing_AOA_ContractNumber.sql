-- 1) rename
EXEC sp_rename 'dbo.KPO_Marketing_AOA_ContractNumber', 'KPO_Marketing_AOA_ContractNumber_Core';

-- 2) create view
IF OBJECT_ID('dbo.KPO_Marketing_AOA_ContractNumber', 'V') IS NOT NULL
    DROP VIEW KPO_Marketing_AOA_ContractNumber;
GO

CREATE VIEW KPO_Marketing_AOA_ContractNumber AS
SELECT
    Attr_RecordID,
    Attr_ContractNumber,
    CONVERT(varchar(10), Attr_ContractDate, 23) AS Attr_ContractDate, 
    Attr_AmendmentNumber,
    CASE WHEN Attr_AmendmentDate IS NULL THEN NULL ELSE CONVERT(varchar(10), Attr_AmendmentDate, 23) END AS Attr_AmendmentDate,
    Attr_ContractorID,
    showInAttr,
    showInSearch
FROM KPO_Marketing_AOA_ContractNumber_Core;
GO

-- 3) replace in PMEDocs_DictionariesList
UPDATE PMEDocs_DictionariesList
SET TableName = 'KPO_Marketing_AOA_ContractNumber_Core'
WHERE TableName = 'KPO_Marketing_AOA_ContractNumber';
GO