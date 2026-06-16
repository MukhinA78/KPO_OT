
-- =============================================
-- Author:		Nikulin, Aleksei
-- Create date: 26/09/2018
-- Modify date: 22/02/2021
-- Description:	The procedure synchronizes KPO_HR_Persons_Main dictionary from OrgChart 
-- =============================================
CREATE PROCEDURE dbo.KPO_HR_Transfer_Persons_Main

AS
BEGIN
	
	-- Update existing records 
	update t
	set	t.Attr_FullName = s.FULL_NAME collate SQL_Latin1_General_CP1_CS_AS,
		t.Attr_EmployeeNumber = s.EMPLOYEE_NUMBER,
		t.Attr_Job = s.PWA_JOB collate SQL_Latin1_General_CP1_CS_AS,
		t.Attr_Department = s.PWA_DEPARTMENT collate SQL_Latin1_General_CP1_CS_AS,
		t.Attr_Division = s.PWA_DIVISION collate SQL_Latin1_General_CP1_CS_AS,
		t.Attr_ContractType = s.PWA_CONTRACT_TYPE collate SQL_Latin1_General_CP1_CS_AS,
		t.Attr_Company= s.PWA_COMPANY collate SQL_Latin1_General_CP1_CS_AS,
		t.Attr_Grade = s.GRADE collate SQL_Latin1_General_CP1_CS_AS,
		t.Attr_AbsenceType = s.PWA_ABSENCE_TYPE collate SQL_Latin1_General_CP1_CS_AS,
		t.Attr_Region = s.REGION_FID,
		t.Attr_Experience = s.EXPERIENCE_ID,
		t.Attr_Classification = s.ECM_CLASSIFICATION collate SQL_Latin1_General_CP1_CS_AS,
		t.Attr_BirthDate = s.BIRTH_DATE,

    t.Attr_Department_ID = s.PWA_DEPARTMENT_REFERENCE collate SQL_Latin1_General_CP1_CS_AS,
    t.Attr_Division_ID = s.PWA_DIVISION_REFERENCE collate SQL_Latin1_General_CP1_CS_AS,
    t.Attr_Job_ID = CONVERT(varchar(50), s.IMS_Position_Id) collate SQL_Latin1_General_CP1_CS_AS,
    t.Attr_Company_ID = s.Company_Code collate SQL_Latin1_General_CP1_CS_AS,
    
    t.Attr_FirstName = s.FirstName collate SQL_Latin1_General_CP1_CS_AS,
    t.Attr_LastName = s.LastName collate SQL_Latin1_General_CP1_CS_AS,
    t.Attr_MiddleName = s.MiddleName collate SQL_Latin1_General_CP1_CS_AS
	from ORGCHART.ORGCHART.dbo.vw_INT_HR_PERSONS s
	left join dbo.KPO_HR_Persons_Main t on s.SYSTEM_ID = t.Attr_RecordID
	where not 
		(
		isnull(t.Attr_FullName,'') = isnull(s.FULL_NAME,'') collate SQL_Latin1_General_CP1_CS_AS and
		isnull(t.Attr_EmployeeNumber, -1) = isnull(s.EMPLOYEE_NUMBER, -1)  and
		isnull(t.Attr_Job, '') = isnull(s.PWA_JOB, '') collate SQL_Latin1_General_CP1_CS_AS and
		isnull(t.Attr_Department, '') = isnull(s.PWA_DEPARTMENT, '') collate SQL_Latin1_General_CP1_CS_AS and
		isnull(t.Attr_Division, '') = isnull(s.PWA_DIVISION, '') collate SQL_Latin1_General_CP1_CS_AS and
		isnull(t.Attr_ContractType, '') = isnull(s.PWA_CONTRACT_TYPE, '') collate SQL_Latin1_General_CP1_CS_AS and
		isnull(t.Attr_Company, '') = isnull(s.PWA_COMPANY, '') collate SQL_Latin1_General_CP1_CS_AS and
		isnull(t.Attr_Grade, '') = isnull(s.GRADE, '') collate SQL_Latin1_General_CP1_CS_AS  and
		isnull(t.Attr_AbsenceType, '') = isnull(s.PWA_ABSENCE_TYPE, '') collate SQL_Latin1_General_CP1_CS_AS and
		isnull(t.Attr_Region, -1) = isnull(s.REGION_FID, -1)  and
		isnull(t.Attr_Experience, -1) = isnull(s.EXPERIENCE_ID, -1) and
		isnull(t.Attr_Classification, '') = isnull(s.ECM_CLASSIFICATION, '') collate SQL_Latin1_General_CP1_CS_AS AND
		isnull(t.Attr_BirthDate, '1900-01-01') = isnull(s.BIRTH_DATE, '1900-01-01') and
		
		isnull(t.Attr_Department_ID, '') = isnull(s.PWA_DEPARTMENT_REFERENCE, '') collate SQL_Latin1_General_CP1_CS_AS and
		isnull(t.Attr_Division_ID, '') = isnull(s.PWA_DIVISION_REFERENCE, '') collate SQL_Latin1_General_CP1_CS_AS and
		isnull(t.Attr_Job_ID, -1) = isnull(CONVERT(varchar(50), s.IMS_Position_Id), '') collate SQL_Latin1_General_CP1_CS_AS and
		isnull(t.Attr_Company_ID, '') = isnull(s.Company_Code, '') collate SQL_Latin1_General_CP1_CS_AS AND

    isnull(t.Attr_FirstName, '') = isnull(s.FirstName, '') collate SQL_Latin1_General_CP1_CS_AS and
    isnull(t.Attr_LastName, '') = isnull(s.LastName, '') collate SQL_Latin1_General_CP1_CS_AS and
    isnull(t.Attr_MiddleName, '') = isnull(s.MiddleName, '') collate SQL_Latin1_General_CP1_CS_AS
		) 

	-- Insert new records
	set identity_insert [KPO_HR_Persons_Main] on 

	insert into [KPO_HR_Persons_Main] (	Attr_RecordID, Attr_FullName, Attr_EmployeeNumber, Attr_Job, Attr_Department, Attr_Division, Attr_ContractType,
										Attr_Company, Attr_Grade, Attr_AbsenceType, Attr_Region, Attr_Experience, Attr_Classification, Attr_BirthDate,
										Attr_Department_ID, Attr_Division_ID, Attr_Job_ID, Attr_Company_ID, Attr_FirstName, Attr_LastName, Attr_MiddleName)
	select	s.SYSTEM_ID,
			s.FULL_NAME collate SQL_Latin1_General_CP1_CS_AS,
			s.EMPLOYEE_NUMBER,
			s.PWA_JOB collate SQL_Latin1_General_CP1_CS_AS,
			s.PWA_DEPARTMENT collate SQL_Latin1_General_CP1_CS_AS,
			s.PWA_DIVISION collate SQL_Latin1_General_CP1_CS_AS,
			s.PWA_CONTRACT_TYPE collate SQL_Latin1_General_CP1_CS_AS,
			s.PWA_COMPANY collate SQL_Latin1_General_CP1_CS_AS,
			s.GRADE collate SQL_Latin1_General_CP1_CS_AS,
			s.PWA_ABSENCE_TYPE collate SQL_Latin1_General_CP1_CS_AS,
			s.REGION_FID,
			s.EXPERIENCE_ID,
			s.ECM_CLASSIFICATION collate SQL_Latin1_General_CP1_CS_AS,
			s.BIRTH_DATE,
			
			s.PWA_DEPARTMENT_REFERENCE collate SQL_Latin1_General_CP1_CS_AS,
			s.PWA_DIVISION_REFERENCE collate SQL_Latin1_General_CP1_CS_AS,
			CONVERT(varchar(50), s.IMS_Position_Id) collate SQL_Latin1_General_CP1_CS_AS,
			s.Company_Code collate SQL_Latin1_General_CP1_CS_AS,

      s.FirstName collate SQL_Latin1_General_CP1_CS_AS,
      s.LastName collate SQL_Latin1_General_CP1_CS_AS,
      s.MiddleName collate SQL_Latin1_General_CP1_CS_AS
	from ORGCHART.ORGCHART.dbo.vw_INT_HR_PERSONS s
	left join dbo.KPO_HR_Persons_Main t on s.SYSTEM_ID = t.Attr_RecordID
	where isnull(t.Attr_RecordID,-1) =-1
				
	set identity_insert [KPO_HR_Persons_Main] off 			

END
GO