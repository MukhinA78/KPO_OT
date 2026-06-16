DECLARE @Tmp TABLE(ID numeric(10,0), DictId numeric(10,0), InternalAttrName nvarchar(32),InternalDataType nvarchar(64)
        ,DisplayOrder int,IsFiltering bit,IsShowInTable bit,IsShowInChoice bit,IsShowInAttribute bit,AttrDisplayType int
        ,AttrValuesDivider nvarchar(16),IsOrdering bit,IsAPrimaryKey bit,refDictId numeric(10,0),refSubtypeId numeric(10,0),IsRequired bit)
        
-- KPO_Marketing_ECP_Period
INSERT @Tmp SELECT 33019, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Period'),
        N'Attr_RecordID', N'Integer', 0,0,0,0,0,0,N'',0,1,NULL,NULL,0
INSERT @Tmp SELECT 33020, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Period'),
        N'Attr_MonthEng', N'String', 1,1,1,1,1,1,N'',1,0,NULL,NULL,1
INSERT @Tmp SELECT 33021, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Period'),
        N'Attr_MonthRus', N'String', 2,1,1,1,1,1,N'',1,0,NULL,NULL,1 
INSERT @Tmp SELECT 33103, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Period'),
        N'Attr_MonthRusB', N'String', 2,1,1,1,1,1,N'',1,0,NULL,NULL,1 

-- KPO_Marketing_ECP_Sender
INSERT @Tmp SELECT 33022, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Sender'),
        N'Attr_RecordID', N'Integer', 0,0,0,0,0,0,N'',0,1,NULL,NULL,0
INSERT @Tmp SELECT 33023, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Sender'),
        N'Attr_FirstNameEng', N'String', 1,1,1,1,1,1,N'',1,0,NULL,NULL,1
INSERT @Tmp SELECT 33024, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Sender'),
        N'Attr_FirstNameRus', N'String', 2,1,1,1,1,1,N'',1,0,NULL,NULL,1    
INSERT @Tmp SELECT 33069, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Sender'),
        N'Attr_FromFirstName', N'String', 2,1,1,1,1,1,N'',1,0,NULL,NULL,1 
INSERT @Tmp SELECT 33070, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Sender'),
        N'Attr_SecondNameEng', N'String', 2,1,1,1,1,1,N'',1,0,NULL,NULL,1 
INSERT @Tmp SELECT 33071, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Sender'),
        N'Attr_SecondNameRus', N'String', 2,1,1,1,1,1,N'',1,0,NULL,NULL,1 
INSERT @Tmp SELECT 33072, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Sender'),
        N'Attr_FromSecondName', N'String', 2,1,1,1,1,1,N'',1,0,NULL,NULL,1 
INSERT @Tmp SELECT 33025, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Sender'),
        N'Attr_PositionEng', N'String', 3,1,1,1,1,1,N'',1,0,NULL,NULL,1
INSERT @Tmp SELECT 33026, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Sender'),
        N'Attr_PositionRus', N'String', 4,1,1,1,1,1,N'',1,0,NULL,NULL,1 

-- KPO_Marketing_ECP_Receiver
INSERT @Tmp SELECT 33027, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Receiver'),
        N'Attr_RecordID', N'Integer', 0,0,0,0,0,0,N'',0,1,NULL,NULL,0
INSERT @Tmp SELECT 33028, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Receiver'),
        N'Attr_FirstNameEng', N'String', 1,1,1,1,1,1,N'',1,0,NULL,NULL,1
INSERT @Tmp SELECT 33029, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Receiver'),
        N'Attr_FirstNameRus', N'String', 2,1,1,1,1,1,N'',1,0,NULL,NULL,1   
INSERT @Tmp SELECT 33073, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Receiver'),
        N'Attr_ToFirstName', N'String', 2,1,1,1,1,1,N'',1,0,NULL,NULL,1
INSERT @Tmp SELECT 33074, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Receiver'),
        N'Attr_SecondNameEng', N'String', 2,1,1,1,1,1,N'',1,0,NULL,NULL,1
INSERT @Tmp SELECT 33075, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Receiver'),
        N'Attr_SecondNameRus', N'String', 2,1,1,1,1,1,N'',1,0,NULL,NULL,1
INSERT @Tmp SELECT 33076, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Receiver'),
        N'Attr_ToSecondName', N'String', 2,1,1,1,1,1,N'',1,0,NULL,NULL,1
INSERT @Tmp SELECT 33030, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Receiver'),
        N'Attr_PositionEng', N'String', 3,1,1,1,1,1,N'',1,0,NULL,NULL,1
INSERT @Tmp SELECT 33031, (SELECT t.ID
        FROM PMEDocs_DictionariesList t
        WHERE t.TableName = N'KPO_Marketing_ECP_Receiver'),
        N'Attr_PositionRus', N'String', 4,1,1,1,1,1,N'',1,0,NULL,NULL,1         
        
SET IDENTITY_INSERT [PMEDocs_DictionariesAttrs] ON
MERGE INTO [PMEDocs_DictionariesAttrs] wt
    USING @Tmp t
    ON wt.DictId = t.DictId and wt.ID = t.ID
    WHEN MATCHED THEN
    UPDATE SET wt.[InternalAttrName] = t.[InternalAttrName],
                wt.[InternalDataType] = t.[InternalDataType],
                wt.[DisplayOrder] = t.[DisplayOrder],
                wt.[IsFiltering] = t.[IsFiltering],
                wt.[IsShowInTable] = t.[IsShowInTable],
                wt.[IsShowInChoice] = t.[IsShowInChoice],
                wt.[IsShowInAttribute] = t.[IsShowInAttribute],
                wt.[AttrDisplayType] = t.[AttrDisplayType],
                wt.[AttrValuesDivider] = t.[AttrValuesDivider],
                wt.[IsOrdering] = t.[IsOrdering],
                wt.[IsAPrimaryKey] = t.[IsAPrimaryKey],
                wt.[refDictId] = t.[refDictId],
                wt.[refSubtypeId] = t.[refSubtypeId],
                wt.[IsRequired] = t.[IsRequired]
    WHEN NOT MATCHED THEN
        INSERT
            ([ID],[DictId],[InternalAttrName],[InternalDataType],[DisplayOrder],[IsFiltering],[IsShowInTable],[IsShowInChoice],[IsShowInAttribute]
            ,[AttrDisplayType],[AttrValuesDivider],[IsOrdering],[IsAPrimaryKey],[refDictId],[refSubtypeId],[IsRequired])
        VALUES
            (t.[ID],t.[DictId],t.[InternalAttrName],t.[InternalDataType],t.[DisplayOrder],t.[IsFiltering],t.[IsShowInTable],t.[IsShowInChoice],t.[IsShowInAttribute]
            ,t.[AttrDisplayType],t.[AttrValuesDivider],t.[IsOrdering],t.[IsAPrimaryKey],t.[refDictId],t.[refSubtypeId],t.[IsRequired]);
SET IDENTITY_INSERT [PMEDocs_DictionariesAttrs] OFF 
GO