package PAWDPERMTEMPLATES::AdminLLRequestHandler::templatessettings

public object saveTemplatesRow inherits PAWDPERMTEMPLATES::AdminLLRequestHandler::AdminLLRequestHandler
	override	List	fPrototype = { 
		{ 'templateID', IntegerType, 'templateID', false },
		{ 'templateName', StringType, 'templateName', false },
		{ 'usersData', StringType, 'usersData', true },
		{ 'clearOwnerRights', BooleanType, 'clearOwnerRights', true }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Dynamic		key, usersData = Web.FromJSON( r.usersData );
		RecArray	uData = RecArray.Create( {'TemplateID', 'TemplateName', 'TemplateDescription', 'UserID', 'UserName', 'PermissionMask', 'ClearOwnerRights'} )
		String		sqlUpdate =	"update [PAWDPermTemplatesData] set [ClearOwnerRights]=" + Str.String( (r.clearOwnerRights)?1:0 ) + " where [TemplateID] = " + Str.String( r.templateID )
		String		sqlStr =	"DECLARE @TemplID [bigint]; " + \
							"DECLARE @TemplName [nvarchar](255); " + \ 
							"DECLARE @TemplDescr [nvarchar](max); " + \
							"DECLARE @UID [bigint]; " + \ 
							"DECLARE @UName [nvarchar](255); " + \
							"DECLARE @Mask [bigint]; " + \
							"DECLARE @ClearOwnerRights [bit]; " + \
							"SET @TemplID = :A1; " + \
							"SET @TemplName = :A2; " + \
							"SET @TemplDescr = :A3; " + \
							"SET @UID = :A4; " + \
							"SET @UName = :A5; " + \
							"SET @Mask = :A6; " + \
							"SET @ClearOwnerRights = :A7; " + \
							"merge [PAWDPermTemplatesData] as target " + \
							"USING (select @TemplID as [TemplateID], @UID as [UserID] ) as source " + \
							"ON (target.TemplateID = source.TemplateID and target.UserID = source.UserID ) " + \
							"WHEN MATCHED THEN UPDATE SET " + \
							"[TemplateID]=@TemplID, " + \
							"[TemplateName]=@TemplName, " + \
							"[TemplateDescription]=@TemplDescr, " + \
							"[UserID]=@UID, " + \
							"[UserName]=@UName, " + \
							"[PermissionMask]=@Mask, " + \
							"[ClearOwnerRights]=@ClearOwnerRights " + \
							"WHEN NOT MATCHED THEN INSERT ( [TemplateID], [TemplateName], [TemplateDescription], [UserID], [UserName], [PermissionMask], [ClearOwnerRights]) VALUES ( @TemplID, @TemplName, @TemplDescr, @UID, @UName, @Mask, @ClearOwnerRights ); " + \
							"SELECT * FROM [PAWDPermTemplatesData] WHERE [TemplateID]=@TemplID"
		
		for key in usersData.Keys()
			RecArray.AddRecord( uData, { 
					r.templateID, 
					r.templateName, 
					r.templateDescription, 
					usersData.( key ).userid, 
					usersData.( key ).userName, 
					usersData.( key ).mask,
					(r.clearOwnerRights)?1:0 
			} )
		end
		Assoc		ret = $SSCOMMON.Utils.execSQLN( prgCtx, this, sqlStr, uData, true ); 
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlUpdate )
		String 		resultStr = $SSCOMMON.Utils.toJSON( ret );
		return 		$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr );
	end
end
