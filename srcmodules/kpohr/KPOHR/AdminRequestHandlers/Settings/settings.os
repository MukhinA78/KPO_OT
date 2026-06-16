package KPOHR::AdminRequestHandlers::Settings

public object settings inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'settings\settings.html'
	public		Dynamic	fExistsClassifications
	public		Dynamic	fExistsCategories
	public		Dynamic fExistsDictionaries
	public		Dynamic fExistsDoumentTypes
	public		Dynamic fExistsUsersGroups
	public		Dynamic fExistsCSObjectTypes
	public		list fExistsWSTypes
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx = .fPrgCtx
		Dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
		.fExistsClassifications = ( allClass.ok ) ? allClass.value : {}
		Dynamic		allCategories = $PAWDAttributes.Utils.GetCategoriesList( prgCtx )
		.fExistsCategories = ( allCategories.ok ) ? allCategories.value : {}
		assoc ots = .getAllObjectTypes()
		.fExistsCSObjectTypes = ( ots.ok ) ? ots.data : {}
		String		actualLocale = "_en_US"
		actualLocale = $KPODICTIONARIES.Utils.GetUserLocale( prgCtx )
		Dynamic		allDictionaries = $KPODICTIONARIES.Utils.GetDictionarys( prgCtx )
		if( allDictionaries.ok )
			RecArray.InsertRecordAt(allDictionaries.value, {undefined, "...", undefined, undefined, "..."},1)
		end
		.fExistsDictionaries =  ( allDictionaries.ok ) ? allDictionaries.value : RecArray.Create({})
		if( allDictionaries.ok )
			RecArray.RenameField( .fExistsDictionaries, "DisplayName_" + actualLocale, "Name" ) 
		end
		.fExistsDoumentTypes = RecArray.Create({"id","name"})
		string sqlStr = "select Attr_RecordID id, Attr_Description name from [KPO_HR_DocumentTypes] order by Attr_Description"
		Assoc	docTypesData = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( docTypesData.ok )
			.fExistsDoumentTypes = docTypesData.data
		end
		assoc ug = $KPOHR.Utils.getTopUsersAndGroupsAssoc( prgCtx )
		list l
		.fExistsUsersGroups = (ug.ok ) ? ug.data : l;
		
		dynamic ws
		assoc WSTypesData = $OTSAPXECM.BusinessObjectConfig.GetRefTypeConfigsForWksp(prgCtx)
		if( WSTypesData.ok )
			for ws in assoc.Keys( WSTypesData.configurations )
				.fExistsWSTypes = list.setAdd(.fExistsWSTypes, assoc{ "id":WSTypesData.configurations.(ws).ReferenceTypeId, "name":WSTypesData.configurations.(ws).ReferenceTypeName})
			end
		end 
		return Undefined
	end

	function getAllObjectTypes()
		Assoc		ret = Assoc.CreateAssoc(),
					checkVal = $DocTemplates.UIAdapter.GetUIDataForConfigureSubTypesPage()
		Dynamic		item
			
		RecArray returnData = RecArray.Create( { "Img", "ID", "Name" } )
		if ( checkVal.ok == TRUE ) 
			Dynamic	STData = checkVal.uiData.nodeDisplayInfo
			for item in STData
				RecArray.AddRecord( returnData, { item.WebNode.GIF(), item.WebNode.fSubtype, item.Name } )
			end
			ret.ok = true
			ret.data = returnData
		else
			ret.ok = false
			ret.data = undefined
			ret.errMsg = checkVal.errMsg
		end
		return ret
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( "HR settings" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOHR' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "HR settings" )//[KPOHR.PersonnelRegisterTitle]
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
