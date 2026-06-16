package KPOHR::AdminRequestHandlers

public object UpdateCategoryValueFromSQLData inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override	String	fHTMLFile = 'UpdateCategoryValueFromSQLData.html'
				Assoc	fData
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		.fData = assoc{}
		Object		prgCtx		=	.PrgSession()
		dynamic res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'UpdateCategoryValueFromSQLData')
		if IsUndefined(res)
			.fData.status = "Not running"
		else
			.fData = res
		end
		if IsFeature(r, "onlyErrs") && r.onlyErrs
			.fData.onlyErrs = true
		end
		
		String stmt = "select top 50 l.ID, l.timestamp, l.nodeID, dt.Name, l.status, l.message from KPO_HR_WSUpdateLog l " + \
						"left join DTreeCore dt on dt.DataID = l.nodeID"
		if .fData.onlyErrs
			stmt += " where l.status = 0"
		end
		stmt +=	" order by l.ID desc"
		Dynamic dbResult = $SSCommon.Utils.execSQL( prgCtx, this, stmt)
		if dbResult.ok
			.fData.log = dbResult.data
		end
		
		return 	Undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( "Update Category Value From SQL Data" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOHR' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "Update Category Value From SQL Data" )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
