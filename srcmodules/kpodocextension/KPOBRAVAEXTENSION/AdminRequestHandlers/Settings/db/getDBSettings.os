package KPOBRAVAEXTENSION::AdminRequestHandlers::Settings::db

public object getDBSettings inherits KPOBRAVAEXTENSION::AdminRequestHandlers::AdminRequestHandler
	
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
			'KpoBravaExtension' + File.Separator()
		
		confAssoc.data = Assoc.CreateAssoc()
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_BravaExt_UseHistory"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_BravaExt_UseHistory.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_BravaExt_UseHistory.sql"
		
		return .ok( ctxOut, confAssoc )
	end
end