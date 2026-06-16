package PAWDATTRIBUTES::AdminLLRequestHandler::DB

public object dbsettings inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler

	override	String	fHTMLFile = 'DB/pawdattributesDBsettings.html'
	public		Assoc	fDBData
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Assoc		confAssoc
		integer		i = 1
		confAssoc.scriptsFolderPath = $Kernel.ModuleSubsystem.GetItem('PAWDATTRIBUTES').PathPrefix() + 'dbschema' + File.Separator() + 'sql' + File.Separator()
		confAssoc.data = Assoc.CreateAssoc()
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "PAWDAttributesSAPAttrMapping"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_PAWDAttributesSAPAttrMapping.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_PAWDAttributesSAPAttrMapping.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "PAWDDocNumbers"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_PAWDDocNumbers.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_PAWDDocNumbers.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "PAWDRegNumberRules"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_PAWDRegNumberRules.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_PAWDRegNumberRules.sql"
		//
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "PAWDStatesUpdateProcurtmentContractsProfile"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_PAWDStatesUpdateProcurtmentContractsProfile.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_PAWDStatesUpdateProcurtmentContractsProfile.sql"
		//
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "PAWDMailContractLog"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_PAWDMailContractLog.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_PAWDMailContractLog.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "CNPProfileBuyersChange"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_CNPProfileBuyersChange.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_CNPProfileBuyersChange.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "regNumBlock"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_regNumBlock.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_regNumBlock.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_SysNameAttributeSeq"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_SysNameAttributeSeq.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_SysNameAttributeSeq.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_SysNameAssignedNodes"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_SysNameAssignedNodes.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_SysNameAssignedNodes.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_SysNameBlock"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_SysNameBlock.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_SysNameBlock.sql"
		
		.fDBData = confAssoc
		return undefined
	end
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PAWDATTRIBUTES_HTML_LABEL.dbSettingsDescr] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDATTRIBUTES' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PAWDATTRIBUTES_HTML_LABEL.dbSettingsDescr] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
