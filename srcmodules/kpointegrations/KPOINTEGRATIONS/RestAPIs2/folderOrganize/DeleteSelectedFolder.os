package KPOINTEGRATIONS::RestAPIs2::folderOrganize

public Object DeleteSelectedFolder inherits KPOINTEGRATIONS::RestAPIs2::folderOrganize::FolderOrganizeAPI

	override	String	fAction = "DeleteSelectedFolder"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes, { 'folderID', IntegerType, 'folderID', FALSE }}
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		objRef	prgCtx = self.fPrgCtx
		
		if ( !IsDefined( prgCtx ) || \
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			.result( self, Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}}) 
		end
		
		string sqlDel = "delete from [KPOFolderOrganizeSettings] where [RootID]=%1"
		sqlDel = str.format( sqlDel, self.fEnvelope.folderID )
		assoc ret = $SSCommon.Utils.execSQL( prgCtx, this, sqlDel, true ) 
		
		.result( self, Assoc{"ok":true,"errMsg":"","statusCode":200, "data": Assoc{"ok":ret.ok, "data":ret } })
	end
end
