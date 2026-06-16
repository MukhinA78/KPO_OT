package KPOINTEGRATIONS::RestAPIs2::folderOrganize

public Object GetHeadersFolderOrganize inherits KPOINTEGRATIONS::RestAPIs2::folderOrganize::FolderOrganizeAPI

	override	String	fAction = "GetHeadersFolderOrganize"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = {}
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		objRef	prgCtx = self.fPrgCtx
		
		if ( !IsDefined( prgCtx ) || \	
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			.result( self, Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}}) 
		end
		
		string sqlGet = "select * from [KPOFolderOrganizeSettings] order by [RootID], [Level]"
		assoc ret = $SSCommon.Utils.execSQL( prgCtx, this, sqlGet, true ) 
		
		.result( self, Assoc{"ok":true,"errMsg":"","statusCode":200, "data": Assoc{"ok":ret.ok, "data":ret } })
	end
end
