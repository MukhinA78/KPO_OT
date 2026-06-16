package KPOHR::AdminRequestHandlers::Settings::Save

public object saveCurrentHRState inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		assoc res
		assoc settings = $KPOHR.SettingsUtils.getOldDataMigrateSettings( prgCtx )
		if( !settings.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( settings ) )
		end
		dynamic srcFolderID = settings.data.srcFolder_ID
		string sqlStr =	"IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('HR_Persons_Before_Update_001') AND type = 'U') " + \
						"BEGIN " + \
							"EXEC( " + \
								"'DROP TABLE [HR_Persons_Before_Update_001]' " + \
							") " + \ 
						"END; " + \
						
						"WITH Buf( DataID, Name, SubType, ModifyDate ) " + \
						"as " + \
						"( " + \
							"select dt.DataID, dt.Name, dt.SubType, dt.ModifyDate from DTree dt " + \
								"inner join DTreeAncestors anc on anc.AncestorID = %1 and anc.DataID = dt.DataID " + \
						") " + \
						"SELECT * INTO  HR_Persons_Before_Update_001 from Buf"
		sqlStr = str.format( sqlStr, srcFolderID ) 
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( res ) )
	end
end
