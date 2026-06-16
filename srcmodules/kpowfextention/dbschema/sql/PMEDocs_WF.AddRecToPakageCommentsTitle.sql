USE [WIN1_CS]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [WIN1_CS].[PMEDocs_WF_AddRecToPakageCommentsTitle]
	@workId int,
	@pakage_name nvarchar(256),
	@package_author nvarchar(256),
	@package_date datetime
AS
BEGIN
	DECLARE @ResultInt int

	SET NOCOUNT ON;

    SELECT RESULT = 'StartInsert'

	INSERT INTO PMEDocs_pakage_comments_title
           ([workId]
           ,[pakage_name]
           ,[package_author]
           ,[package_date])
     VALUES
           (@workId
           ,@pakage_name
           ,@package_author
           ,@package_date)

	SELECT RESULT = 'EndInsert'

	SET @ResultInt = SCOPE_IDENTITY()
	
	SELECT RESULT = @ResultInt

	RETURN @ResultInt
END
GO