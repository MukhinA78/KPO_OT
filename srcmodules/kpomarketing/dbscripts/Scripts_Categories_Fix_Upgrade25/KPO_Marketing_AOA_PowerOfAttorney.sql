-- 1) rename
EXEC sp_rename 'dbo.KPO_Marketing_AOA_PowerOfAttorney', 'KPO_Marketing_AOA_PowerOfAttorney_Core';

-- 2) create view
IF OBJECT_ID('dbo.KPO_Marketing_AOA_PowerOfAttorney', 'V') IS NOT NULL
    DROP VIEW KPO_Marketing_AOA_PowerOfAttorney;
GO

CREATE VIEW KPO_Marketing_AOA_PowerOfAttorney AS
SELECT
    Attr_RecordID,
    Attr_PositionFrom,
    Attr_SellerNameEng,
    Attr_SellerNameRus,
    Attr_SellerNameFrom,
    Attr_Position,
    Attr_PositionRus,
    CONVERT(varchar(10), Attr_AttorneyDate, 23) AS Attr_AttorneyDate, 
    showInAttr,
    showInSearch
FROM KPO_Marketing_AOA_PowerOfAttorney_Core;
GO

-- 3) replace in PMEDocs_DictionariesList
UPDATE PMEDocs_DictionariesList
SET TableName = 'KPO_Marketing_AOA_PowerOfAttorney_Core'
WHERE TableName = 'KPO_Marketing_AOA_PowerOfAttorney';
GO
