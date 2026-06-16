package KPOHR::AdminRequestHandlers::Settings::Save

public object saveDictionariesMapSettings inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override 	List fPrototype =\
				{\
					{ "data",StringType, "Data for save", true, Undefined }
				}
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		if( !isFeature( r, 'data' ) )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( assoc{"ok":false, "errMsg":"The request is no contain parameter (data)."} ) )
		end
		Dynamic data = Web.FromJSON( r.data )
		if( isUndefined( data ) || isError( data ) )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( assoc{"ok":false, "errMsg":"The request is contain incorrect value into parameter (data)."} ) )
		end
		integer i = 1
		assoc row
		list rows = data.map
		CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpohr', 'XMLDictionariesMap', data.tags )
		
		recArray dataArray = RecArray.Create( { "Enabled", "DictID", "DictName", "KeyField", "FieldID", "FieldName" } )
		string sqlStr = "delete from [KPOHR_XML_Dictionaries_Map]"
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( res ) )
		end
		if( Length(rows) > 0 )
			for( i = 1; i<=Length(rows); i+=1 )
				row = rows[i]
				RecArray.AddRecord( dataArray, { 	(row.isEnabled)?1:0,
													row.dictionaryID,
													(row.dictionaryName)?row.dictionaryName:"", 
													row.keyField,
													row.fieldID,
													(row.fieldName)?row.fieldName:"" } )
			end
			sqlStr = 	"insert into [KPOHR_XML_Dictionaries_Map] " +
						"( [Enabled], [DictID], [DictName], [KeyField], [FieldID], [FieldName] ) " +
						"values( :A1, :A2, :A3, :A4, :A5, :A6 )"
			res = $SSCOMMON.Utils.execSQLN( prgCtx, this, sqlStr, dataArray, true )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( res ) )
		else 
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( assoc{ "ok":true } ) )
		end
	end
end
