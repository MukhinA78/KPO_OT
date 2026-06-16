package PAWDATTRIBUTES::AdminLLRequestHandler::regNumberSettings

public object regnumbersettings inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override	String	fHTMLFile = 'reg\regnumbersettings.html';
	public		Dynamic	fSettings
	public		Integer	fCountRecords = 0;
	public		Integer	fPageCount = 0;
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		Assoc		retCount
		
		Integer		countRecordOnPage = 20
		String		sqlCount = "select count(*) as countRecs from [PAWDRegNumberRules]"
		retCount	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlCount )
		if ( retCount.ok && retCount.data[1].countRecs )
			.fCountRecords = retCount.data[1].countRecs
		end
		Integer Round = Math.Round( ( .fCountRecords - 1 ) / countRecordOnPage )
		if ( Round * countRecordOnPage < ( .fCountRecords ) )
			Round = Round + 1
		end
		.fPageCount = Round
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PAWDATTRIBUTES_HTML_LABEL.regnumbersettingsdescr] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDATTRIBUTES' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PAWDATTRIBUTES_HTML_LABEL.regnumbersettingsdescr] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
