package PAWDATTRIBUTES::AdminLLRequestHandler::mapping

public object sapattrmappingsettings inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override	String	fHTMLFile = 'mapping/sapattrmappingsettings.html';
	public		Dynamic		fExistsClassifications;
	public		Dynamic		fExistsCategories;
	public		Integer		fCountRecords = 0;
	public		Integer		fPageCount = 0;
	public		List		fMapPermitedClassifications = {};
	public		List		fMapDeniedClassifications = {};
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		Dynamic		tmp, allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
		Dynamic		allCategories = $PAWDAttributes.Utils.GetCategoriesList( prgCtx )
		Assoc		retCount
		tmp = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'MapPermitedClassifications' )
		.fMapPermitedClassifications =  ( tmp && IsNotError( tmp ) )?tmp:{}
		tmp = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'MapDeniedClassifications' )
		.fMapDeniedClassifications =  ( tmp && IsNotError( tmp ) )?tmp:{}
		Integer		countRecordOnPage = 4;
		String		sqlCount = "with AllRecords as ( select DENSE_RANK() OVER ( ORDER BY ClassID ) AS GroupID, * from [PAWDAttributesSAPAttrMapping] ) select max( GroupID ) as countRecs from AllRecords"
		retCount	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlCount )
		if ( retCount.ok && retCount.data[1].countRecs )
			.fCountRecords = retCount.data[1].countRecs
		end
		
		
		Integer Round = Math.Round( ( .fCountRecords - 1 ) / countRecordOnPage )
		if ( Round * countRecordOnPage < ( .fCountRecords ) )
			Round = Round + 1
		end
		.fPageCount = Round;
		if( allClass.ok && Length( allClass.value ) > 0 )
			RecArray.DropRecord( allClass.value, 1 )
		end
		.fExistsClassifications = ( allClass.ok ) ? allClass.value : {}
		.fExistsCategories = ( allCategories.ok ) ? allCategories.value : {}
		return undefined
	end
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png";
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PAWDATTRIBUTES_HTML_LABEL.sapattrmappingsettingsDescr] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDATTRIBUTES' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PAWDATTRIBUTES_HTML_LABEL.sapattrmappingsettingsDescr] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
