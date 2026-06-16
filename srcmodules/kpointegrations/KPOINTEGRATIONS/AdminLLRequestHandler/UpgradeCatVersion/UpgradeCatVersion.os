package KPOINTEGRATIONS::AdminLLRequestHandler::UpgradeCatVersion

public Object UpgradeCatVersion inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	String	fHTMLFile = 'UpgradeCatVersion\index.html'
				Assoc	fData
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		.fData = assoc{}
		Object		prgCtx		=	.PrgSession()
		//dynamic res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpointegrations', 'UpgradeCatVersion')
		dynamic res = $LLIAPI.MemcachedUtil.GetValue( prgCtx, "kpointegrations", "UpgradeCatVersion" )
				
		if( res.ok && res.found )
			.fData = res.value
		else
			.fData.status = "Not running"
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
		guiComponents.title.SetTitle1( "Upgrade Category Version" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOINTEGRATIONS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "Upgrade Category Version" )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end

end
