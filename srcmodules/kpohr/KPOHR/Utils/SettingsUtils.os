package KPOHR::Utils

public object SettingsUtils inherits KPOHR::KpohrRoot
	
	function assoc getOldDataMigrateSettings( object prgCtx )
		assoc ret
		dynamic params = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'OldDataMigrateSettings' )
		ret = assoc{"ok":true, "errMsg":"", 
			"data": params }
		return ret
	end
	
	function assoc getAttrsMapSettings( object prgCtx )
		assoc ret
		dynamic params = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'XMLAttributesMap' )
		if( !isDefined( params ) )
			ret = assoc{"ok":true, "errMsg":"", 
			"data": assoc{	"map":{}, 
							"rootTag": "",
							"csObjectType": undefined,
							"rootFolder_PathSaved": "",
							"rootFolder_ID": undefined
						 } }
			return ret
		end
		if( !isfeature(params,'rootTag') )
			params.rootTag = ""
		end 
		if( !isfeature(params,'rootFolder_PathSaved') )
			params.rootFolder_PathSaved = ""
		end 
		if( !isfeature(params,'rootFolder_ID') )
			params.rootFolder_ID = undefined
		end 
		if( !isfeature(params,'csObjectType') )
			params.csObjectType = undefined
		end 
		string sqlStr = "select * from [KPOHR_XML_Attributes_Map] order by [XMLTag] desc"
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		ret = assoc{"ok":res.ok, "errMsg":res.errMsg, 
			"data": assoc{	"map":res.data, 
							"rootTag": params.rootTag,
							"csObjectType": params.csObjectType,
							"rootFolder_PathSaved": params.rootFolder_PathSaved,
							"rootFolder_ID": params.rootFolder_ID
						 } }
		return ret
	end
	
	function assoc getEmployeeAttrsMapSettings( object prgCtx )
		assoc ret
		dynamic params = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'XMLEmployeeAttributesMap' )
		if( !isDefined( params ) )
			ret = assoc{"ok":true, "errMsg":"", 
			"data": assoc{	"map":{}, 
							"rootTag": "",
							"csObjectType": undefined,
							"rootFolder_PathSaved": "",
							"rootFolder_ID": undefined,
							"fullNameDictionatyID": undefined,
							"fullNameDictionatyFieldID": undefined,
							"CVRecordID":undefined,
							"DocumentTypeCategoryID":undefined,
							"DocumentTypeAttributeID":undefined
						 } }
			return ret
		end
		if( !isfeature(params,'rootTag') )
			params.rootTag = ""
		end 
		if( !isfeature(params,'rootFolder_PathSaved') )
			params.rootFolder_PathSaved = ""
		end 
		if( !isfeature(params,'rootFolder_ID') )
			params.rootFolder_ID = undefined
		end 
		if( !isfeature(params,'csObjectType') )
			params.csObjectType = undefined
		end
		if( !isfeature(params,'fullNameDictionatyID') )
			params.fullNameDictionatyID = undefined
		end
		if( !isfeature(params,'fullNameDictionatyFieldID') )
			params.fullNameDictionatyFieldID = undefined
		end
		if( !isfeature(params,'CVRecordID') )
			params.CVRecordID = undefined
		end
		if( !isfeature(params,'DocumentTypeCategoryID') )
			params.DocumentTypeCategoryID = undefined
		end
		if( !isfeature(params,'DocumentTypeAttributeID') )
			params.DocumentTypeAttributeID = undefined
		end
		string sqlStr = "select * from [KPOHR_XML_EmployeeAttributes_Map] order by [XMLTag] desc"
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		ret = assoc{"ok":res.ok, "errMsg":res.errMsg, 
			"data": assoc{	"map":res.data, 
							"rootTag": params.rootTag,
							"csObjectType": params.csObjectType,
							"rootFolder_PathSaved": params.rootFolder_PathSaved,
							"rootFolder_ID": params.rootFolder_ID,
							"fullNameDictionatyID": params.fullNameDictionatyID,
							"fullNameDictionatyFieldID": params.fullNameDictionatyFieldID,
							"CVRecordID":params.CVRecordID,
							"DocumentTypeCategoryID":params.DocumentTypeCategoryID,
							"DocumentTypeAttributeID":params.DocumentTypeAttributeID
						 } }
		return ret
	end
	
	function assoc getDictionariesMapSettings( object prgCtx )
		dynamic params = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'XMLDictionariesMap' )
		if( !isfeature(params,'columnTag') )
			params = Assoc{
				"columnTag": "",
				"dictionaryTag": "",
				"recordTag": "",
				"rootTag": ""
			}
		end 
		string sqlStr = "select * from [KPOHR_XML_Dictionaries_Map] order by [DictID] desc"
		assoc mapData, ret, res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( res.ok )
			integer i = 1
			dynamic item
			for( i = 1; i <= Length( res.data ); i+=1 )
				item = res.data[i]
				if( !isFeature( mapData, item.DictID ) )
					mapData.( item.DictID ) = assoc{ \
						"DictID":item.DictID, \
						"DictName":item.DictName, \
						"Enabled":item.Enabled, \
						"KeyField":item.KeyField, \
						"fields":{ assoc{"FieldID":item.FieldID, "FieldName":item.FieldName} }
					}
				else
					mapData.( item.DictID ).fields = { @mapData.( item.DictID ).fields, 
						assoc{"FieldID":item.FieldID, "FieldName":item.FieldName}
					}
				end
			end
			list listMapData, keys = Assoc.Keys( mapData )
			for( i = 1; i <= Length( keys ); i+=1 )
				listMapData = {@listMapData, mapData.( keys[i] ) }
			end
			ret = assoc{"ok":res.ok, "errMsg":res.errMsg, "data": assoc{ "map":listMapData, "tags": params} }
		else
			ret = res
		end
		return ret
	end
end
