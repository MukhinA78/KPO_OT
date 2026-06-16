IF EXISTS (SELECT * FROM sys.indexes WHERE name = 'NCl_FullName_KPO_HR_CV_Exported_History' AND object_id = OBJECT_ID('KPO_HR_CV_Exported_History'))
BEGIN
    DROP INDEX NCl_FullName_KPO_HR_CV_Exported_History ON KPO_HR_CV_Exported_History;
END

IF EXISTS (SELECT * FROM sys.indexes WHERE name = 'NCl_BirthDate_KPO_HR_CV_Exported_History' AND object_id = OBJECT_ID('KPO_HR_CV_Exported_History'))
BEGIN
    DROP INDEX NCl_BirthDate_KPO_HR_CV_Exported_History ON KPO_HR_CV_Exported_History;
END