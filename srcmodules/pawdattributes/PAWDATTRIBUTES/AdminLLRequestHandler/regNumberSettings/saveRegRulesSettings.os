package PAWDATTRIBUTES::AdminLLRequestHandler::regNumberSettings

public object saveRegRulesSettings inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override	List	fPrototype = {
		{ 'data', StringType, 'data', FALSE }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		ret = Assoc{ "ok" : true, "errMsg" : "" }
		Dynamic		item, databuf
		
		RecArray	data = RecArray.Create({"FolderID1", "FolderID", "FolderName", "InitNumber", "FolderID2", "FolderName1", "InitNumber1", "FolderID3"})
		String 		sqlIns = 	"merge [PAWDRegNumberRules] as target " + \
								"USING (select :A1 as ID ) as source " + \
								"ON (target.FolderID = source.ID) " + \
								"WHEN MATCHED THEN UPDATE SET [FolderID]=:A2, [FolderName]=:A3, [InitNumber]=:A4 " + \
								"WHEN NOT MATCHED THEN INSERT ( [FolderID], [FolderName], [InitNumber]) VALUES ( :A5, :A6, :A7 ); " + \
								"SELECT [FolderID] FROM [PAWDRegNumberRules] WHERE [FolderID]=:A8"
		if( r.data ) 
			databuf = Web.FromJSON( r.data )
			for item in databuf
				if( IsFeature( item, 'folderName' ) )
					item.folderName = Web.DecodeForURL( item.folderName )
				end
				RecArray.AddRecord( data, { item.folderID, item.folderID, item.folderName, item.initNumber, item.folderID, item.folderName, item.initNumber, item.folderID } )
			end
			if( Length( data ) > 0 )
				ret = $SSCOMMON.Utils.execSQLN( prgCtx, this, sqlIns, data, true )
			else
				//ret = Assoc{"ok":false, "errMsg":"Data is empty."}
			end
		else
			ret = Assoc{"ok":false, "errMsg":"Incorrect data for save."}
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
end
