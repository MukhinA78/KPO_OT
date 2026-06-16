package KPOINTEGRATIONS::RestAPIs2::folderOrganize

public Object SaveFolderOrganize inherits KPOINTEGRATIONS::RestAPIs2::folderOrganize::FolderOrganizeAPI

	override	String	fAction = "SaveFolderOrganize"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
			{ 'saveData', StringType, 'saveData', FALSE },
			{ 'ClassificationID', IntegerType, 'ClassificationID', FALSE }
		}
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		objRef	prgCtx = self.fPrgCtx
		
		if ( !IsDefined( prgCtx ) || \	
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			.result( self, Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}})
		end
		
		Dynamic saveData = Web.FromJSON(self.fEnvelope.saveData )
		
		if( Length( saveData ) > 0 ) 
			RecArray	data = RecArray.Create( {'Level', 'RootID', 'RootName', 'CatID', 'AttrID', 'AttrType', 'DictID', 'FieldID', 'ClassificationID' } )
			integer i
			for( i = 1; i<=Length( saveData ); i+=1)
				RecArray.AddRecord( data, { saveData[i].level,
											saveData[i].rootID, 
											saveData[i].rootName, 
											saveData[i].catID,
											saveData[i].attrID, 
											saveData[i].attrType,
											saveData[i].dictID,
											saveData[i].dictField,
											self.fEnvelope.ClassificationID
											} )
			end
			Assoc		ret
			string sqlDel = "delete from [KPOFolderOrganizeSettings] where [RootID]=%1"
			sqlDel = str.format( sqlDel, saveData[1].rootID )
			
			ret = $SSCommon.Utils.execSQL( prgCtx, this, sqlDel, true ) 
			if( ret.ok )
				string sqlIns = "insert into [KPOFolderOrganizeSettings]([Level],[RootID],[RootName],[CatID],[AttrID],[AttrType],[DictID],[FieldID],[ClassificationID] ) values ( "
				sqlIns += 		":A1, :A2, :A3, :A4, :A5, :A6, :A7, :A8, :A9 ) "
				ret = $SSCommon.Utils.execSQLN( prgCtx, this, sqlIns, data, true )
			end
			.result( self, Assoc{"ok":true,"errMsg":"","statusCode":200, "data": Assoc{"ok":ret.ok, "data":ret } })
		end
		.result( self, Assoc{"ok":true,"errMsg":"","statusCode":200, "data":Assoc{"ok":false,"errMsg":"No data for save." } })
	end
end
