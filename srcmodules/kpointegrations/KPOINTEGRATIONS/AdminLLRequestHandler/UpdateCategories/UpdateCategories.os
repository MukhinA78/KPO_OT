package KPOINTEGRATIONS::AdminLLRequestHandler::UpdateCategories

public object UpdateCategories inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler

	override	Boolean	fEnabled = true
	override	String	fHTMLFile = 'UpdateCategories\index.html'
	override	List	fPrototype = { \
							{ 'parentID', IntegerType, 'parentID', true }, \
							{ 'SubType', IntegerType, 'SubType', true }, \
							{ 'Query', StringType, 'Query', true }, \
							{ 'RangeCount', IntegerType, 'RangeCount', true } \
						}
	integer		fCount
	integer		fParentID
	integer		fSubType
	string		fQuery
	Dynamic		fDataForUpdate
	Dynamic		fHarvesterSettings
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		Assoc ret = $KPOINTEGRATIONS.Utils.GetDataForUpdateCategories(prgCtx,
			r.parentID,
			r.subType,
			r.Query,
			r.RangeCount)
		
		.fParentID = ( r.parentID ) ? r.parentID : undefined
		.fSubType = ( r.subType ) ? r.subType : 144
		.fQuery = ( r.Query ) ? r.Query : ''
		.fCount = (ret.count) ? ret.count : 0
		.fDataForUpdate = ret.dataForUpdate
		.fHarvesterSettings = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'KPOINTEGRATION', 'DOCHARVESTERSETTINGS')
		if (.fHarvesterSettings)
			.fHarvesterSettings = Web.ToJSON(.fHarvesterSettings)
		else
			.fHarvesterSettings = "{""harvesterURL"":"""",""clients"":[]}"
		end
		
		return undefined
	end
	override function SubclassExecuteComponents()
		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( "Updating the attributes of child documents" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOINTEGRATIONS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "Updating the attributes of child documents" )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
