DECLARE @Tmp TABLE(ID numeric(10,0),AttrName nvarchar(256),languageCode nvarchar(11))
        
-- KPO_Marketing_ECP_Period
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_RecordID' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Period')), 
        N'ID',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_RecordID' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Period')), 
        N'ID',N'_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_MonthEng' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Period')), 
        N'MonthEng',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_MonthEng' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Period')), 
        N'MonthEng ',N'_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_MonthRus' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Period')), 
        N'MonthRus',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_MonthRus' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Period')), 
        N'MonthRus',N'_ru_RU' 
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_MonthRusB' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Period')), 
        N'MonthRusB',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_MonthRusB' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Period')), 
        N'MonthRusB',N'_ru_RU' 
        
-- KPO_Marketing_ECP_Sender
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_RecordID' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'ID',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_RecordID' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'ID',N'_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_FirstNameEng' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'First Name Eng',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_FirstNameEng' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'First Name Eng',N'_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_FirstNameRus' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'First Name Rus',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_FirstNameRus' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'First Name Rus',N'_ru_RU'        
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_FromFirstName' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'From First Name',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_FromFirstName' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'From First Name',N'_ru_RU'  
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_SecondNameEng' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'Second Name Eng',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_SecondNameEng' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'Second Name Eng',N'_ru_RU'  
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_SecondNameRus' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'Second Name Rus',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_SecondNameRus' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'Second Name Rus',N'_ru_RU' 
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_FromSecondName' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'From Second Name',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_FromSecondName' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'From Second Name',N'_ru_RU' 
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_PositionEng' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'PositionEng',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_PositionEng' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'PositionEng',N'_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_PositionRus' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'PositionRus',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_PositionRus' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Sender')), 
        N'PositionRus',N'_ru_RU' 

-- KPO_Marketing_ECP_Receiver
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_RecordID' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'ID',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_RecordID' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'ID',N'_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_FirstNameEng' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'First Name Eng',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_FirstNameEng' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'First Name Eng',N'_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_FirstNameRus' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'First Name Rus',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_FirstNameRus' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'First Name Rus',N'_ru_RU'      
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_ToFirstName' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'To First Name',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_ToFirstName' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'To First Name',N'_ru_RU'   	
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_SecondNameEng' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'Second Name Eng',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_SecondNameEng' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'Second Name Eng',N'_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_SecondNameRus' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'Second Name Rus',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_SecondNameRus' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'Second Name Rus',N'_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_ToSecondName' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'To Second Name',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_ToSecondName' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'To Second Name',N'_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_PositionEng' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'PositionEng',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_PositionEng' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'PositionEng',N'_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_PositionRus' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'PositionRus',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
        FROM PMEDocs_DictionariesAttrs t
        WHERE t.InternalAttrName = N'Attr_PositionRus' 
        and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
        WHERE dl.TableName = N'KPO_Marketing_ECP_Receiver')), 
        N'PositionRus',N'_ru_RU' 

MERGE INTO [PMEDocs_AttrNames] wt
    USING @Tmp t
    ON wt.ID = t.ID and wt.languageCode = t.languageCode
    WHEN MATCHED THEN
    UPDATE SET wt.[AttrName] = t.[AttrName]
    WHEN NOT MATCHED THEN
        INSERT
            ([ID]
           ,[AttrName]
           ,[languageCode])
        VALUES
            (t.[ID]
           ,t.[AttrName]
           ,t.[languageCode]);
GO
