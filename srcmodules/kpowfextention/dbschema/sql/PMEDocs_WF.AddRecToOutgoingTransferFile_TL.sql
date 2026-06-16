USE [WIN1_CS]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
ALTER PROCEDURE [WIN1_CS].[PMEDocs_WF_AddRecToOutgoingTransferFile_TP]
	@project_name				nvarchar(256),
	@subproject_name			nvarchar(256),
	@contract_num				nvarchar(128),
	@contract_name				nvarchar(256),
	@sheet_num					nvarchar(32),
	@sender_company_name		nvarchar(128),
	@sender_fio					nvarchar(128),
	@receiver_company_name		nvarchar(128),
	@receiver_fio				nvarchar(128),
	@receiver_position 			nvarchar(128),	
	@date_sent 					datetime,
	@contractorMail 			nvarchar(255)
AS
BEGIN
	
	DECLARE @ResultInt int
	
	SET NOCOUNT ON;

	SELECT RESULT = 'StartInsert'
	
    INSERT INTO PMEDocs_outgoing_transfer_file_title_page
           ([project_name]
           ,[subproject_name]
           ,[contract_num]
           ,[contract_name]
		   ,[sheet_num]
		   ,[sender_company_name]
           ,[sender_fio]
           ,[receiver_company_name]
           ,[receiver_fio]
           ,[receiver_position]
           ,[date_sent]
		   ,[contractorMail])
     VALUES
           (@project_name
           ,@subproject_name
           ,@contract_num
           ,@contract_name
		   ,@sheet_num
		   ,@sender_company_name
           ,@sender_fio
           ,@receiver_company_name
           ,@receiver_fio
           ,@receiver_position
           ,@date_sent
		   ,@contractorMail)

	SELECT RESULT = 'EndInsert'

	SET @ResultInt = SCOPE_IDENTITY()
	SELECT RESULT = @ResultInt
	RETURN @ResultInt
END
GO