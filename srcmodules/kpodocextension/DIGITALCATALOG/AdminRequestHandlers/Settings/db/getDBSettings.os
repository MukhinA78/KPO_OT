package DIGITALCATALOG::AdminRequestHandlers::Settings::db

public object getDBSettings inherits DIGITALCATALOG::AdminRequestHandlers::AdminRequestHandler
	
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object	prgCtx	= .PrgSession()
		boolean	isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		
		if( !isAdmin )
			return .err( ctxOut, "Sorry, you don't have permissions for this request." )
		end
		
		Assoc		confAssoc
		integer		i = 1
		confAssoc.scriptsFolderPath = $Kernel.ModuleSubsystem.GetItem('KPODOCEXTENSION').PathPrefix() + \
			'dbschema' + File.Separator() + \
			'sql' + File.Separator() + \
			'DigitalCatalog' + File.Separator()
		
		confAssoc.data = Assoc.CreateAssoc()
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_DDCatalog_Settings"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_DDCatalog_Settings.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_DDCatalog_Settings.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_DDCatalog_PrCreationQueue"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_DDCatalog_PrCreationQueue.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_DDCatalog_PrCreationQueue.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_DDCatalog_LLAttrDataExtension"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_DDCatalog_LLAttrDataExtension.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_DDCatalog_LLAttrDataExtension.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_DDCatalog_LLAttrDefExtension"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_DDCatalog_LLAttrDefExtension.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_DDCatalog_LLAttrDefExtension.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_DDCatalog_CompletionHistory"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_DDCatalog_CompletionHistory.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_DDCatalog_CompletionHistory.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_EDPM_DDMList"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_EDPM_DDMList.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_EDPM_DDMList.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_EDPM_DDMDocumentsList"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_EDPM_DDMDocumentsList.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_EDPM_DDMDocumentsList.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_EDPM_DDMDocumentsRoles"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_EDPM_DDMDocumentsRoles.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_EDPM_DDMDocumentsRoles.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_DDM_WWork_Extension"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_DDM_WWork_Extension.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_DDM_WWork_Extension.sql"
		
		return .ok( ctxOut, confAssoc )
	end
end