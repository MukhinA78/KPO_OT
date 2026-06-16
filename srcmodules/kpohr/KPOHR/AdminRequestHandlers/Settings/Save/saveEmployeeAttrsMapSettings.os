package KPOHR::AdminRequestHandlers::Settings::Save

public object saveEmployeeAttrsMapSettings inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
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
		list rows = data.map.mapRows
		string rootTag = data.rootTag
		
		string rootFolder_PathSaved = data.rootFolder_PathSaved
		integer rootFolder_ID = ( Type(data.rootFolder_ID) == IntegerType ) ? \
									data.rootFolder_ID : \
									Str.StringToInteger( data.rootFolder_ID )
		integer csObjectType = ( Type(data.csObjectType) == IntegerType ) ? \
									data.csObjectType : \
									Str.StringToInteger( data.csObjectType )
		integer fullNameDictionatyID = ( Type(data.fullNameDictionatyID) == IntegerType ) ? \
									data.fullNameDictionatyID : \
									Str.StringToInteger( data.fullNameDictionatyID )
		integer fullNameDictionatyFieldID = ( Type(data.fullNameDictionatyFieldID) == IntegerType ) ? \
									data.fullNameDictionatyFieldID : \
									Str.StringToInteger( data.fullNameDictionatyFieldID )
		integer CVRecordID = ( Type(data.CVRecordID) == IntegerType ) ? \
									data.CVRecordID : \
									Str.StringToInteger( data.CVRecordID )
		integer DocumentTypeCategoryID = ( Type(data.DocumentTypeCategoryID) == IntegerType ) ? \
									data.DocumentTypeCategoryID : \
									Str.StringToInteger( data.DocumentTypeCategoryID )
		integer DocumentTypeAttributeID = ( Type(data.DocumentTypeAttributeID) == IntegerType ) ? \
									data.DocumentTypeAttributeID : \
									Str.StringToInteger( data.DocumentTypeAttributeID )
		CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpohr', 'XMLEmployeeAttributesMap', 
			assoc{	"rootTag":rootTag,
					"rootFolder_PathSaved":rootFolder_PathSaved,
					"rootFolder_ID": rootFolder_ID,
					"csObjectType": csObjectType,
					"fullNameDictionatyID": fullNameDictionatyID,
					"fullNameDictionatyFieldID": fullNameDictionatyFieldID,
					"CVRecordID":CVRecordID,
					"DocumentTypeCategoryID":DocumentTypeCategoryID,
					"DocumentTypeAttributeID":DocumentTypeAttributeID } )
		recArray dataArray = RecArray.Create( {"XMLTag", "IsKey", "XMLValueTag", "CatID", "AttrID", "DictID", "IsMainDict", "DictFieldID", "AttrType"} ) 
		string sqlStr = "delete from [KPOHR_XML_EmployeeAttributes_Map]"
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( res ) )
		end
		if( Length(rows) > 0 )
			for( i = 1; i<=Length(rows); i+=1 )
				row = rows[i]
				RecArray.AddRecord( dataArray, { 	(row.TagName)?row.TagName:"", 
													(row.IsUniqueKey)?1:0,
													(row.ValueTagName)?row.ValueTagName:"",
													(row.CategoryID)?row.CategoryID:-1,
													(row.AttrID)?row.AttrID:-1,
													row.DictID,
													(row.IsMainDict)?1:0,
													row.DictFieldID,
													row.AttrType } )
			end
			sqlStr = 	"insert into [KPOHR_XML_EmployeeAttributes_Map] " +
						"( [XMLTag], [IsKey], [XMLValueTag], [CatID], [AttrID], [DictID], [IsMainDict], [DictFieldID], [AttrType] ) " +
						"values( :A1, :A2, :A3, :A4, :A5, :A6, :A7, :A8, :A9 )"
			res = $SSCOMMON.Utils.execSQLN( prgCtx, this, sqlStr, dataArray, true )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( res ) )
		else 
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( assoc{ "ok":true } ) )
		end
	end
end
