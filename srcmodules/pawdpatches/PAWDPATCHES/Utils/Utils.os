package PAWDPATCHES::Utils

public object Utils inherits PAWDPATCHES::PAWDPatchesRoot

	public function string getSortDefaultParam( object prgCtx, integer userId, DAPINODE node, string sort = "")
		integer subtype = node.pSubType
		string	ret = "",
		sqlStr1 =	"select * from [KPODefaultSortColumns] where UserID = %1 and SubType = %2",		
		sqlStr2 =	"merge [KPODefaultSortColumns] as target " + \
					"USING (select %1 as UserID, %2 as SubType ) as source " + \
					"ON (target.UserID = source.UserID and target.SubType = source.SubType ) " + \
					"WHEN MATCHED THEN UPDATE SET [Sort]='%3' " + \
					"WHEN NOT MATCHED THEN INSERT (  [UserID], [SubType], [Sort] ) VALUES ( %1, %2, '%3' );"
		if( sort )
			sqlStr2 = str.format( sqlStr2, userId, subtype, sort )
			$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr2, true )
			return sort
		else
			sqlStr1 = str.format( sqlStr1, userId, subtype )
			Assoc data = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr1 )
			if ( data.ok && Length( data.data ) > 0 )
				return data.data[1].sort
			end
		end
		return	ret
	end
	
	public	function Assoc getClassificationBranch( Object prgCtx, Integer RootClassificationID )
		String	sqlStr =	"with TreeData( DataID, ParentID, Name ) "
				sqlStr +=	"as	( "
				sqlStr +=	"select DataID, ParentID, Name from DTree where SubType = 199 and DataID = " + Str.String( RootClassificationID ) + " "
				sqlStr +=	"union all "
				sqlStr +=	"select t.DataID, t.ParentID, t.Name from DTree t "
				sqlStr +=	"inner join TreeData  t1 on SubType = 199 and t1.DataID = t.ParentID "
				sqlStr +=	") "
				sqlStr +=	"select DataID from TreeData "
		Assoc	ret = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		return ret
	end
	
	public	function Boolean checkContainClassificationInBranch( Object prgCtx, Integer RootClassificationID, Integer checkClassification )
		Boolean res
		String	sqlStr =	"with TreeData( DataID, ParentID, Name ) "
				sqlStr +=	"as	( "
				sqlStr +=	"select DataID, ParentID, Name from DTree where SubType = 199 and DataID = " + Str.String( RootClassificationID ) + " "
				sqlStr +=	"union all "
				sqlStr +=	"select t.DataID, t.ParentID, t.Name from DTree t "
				sqlStr +=	"inner join TreeData  t1 on SubType = 199 and t1.DataID = t.ParentID "
				sqlStr +=	") "
				sqlStr +=	"select DataID from TreeData where DataID = " + Str.String( checkClassification ) + " "
		Assoc	ret = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( ret.ok && Length( ret.data ) > 0)
			res = true
		else
			res = false
		end
		return res
	end
	
	public function Assoc getSettings( Object prgCtx )
		Assoc		settings	=	Assoc{
			"Constants" : Assoc{
				"ContractAwardClassification": Assoc{
					"name":	[PAWD_PATCHES.ContractAwardClassification],
					"nik":"ContractAwardClassification",
					"type":	"classification",
					"value": undefined
				},
				"IsMainActivityFolderClassification": Assoc{
					"name":	[PAWD_PATCHES.IsMainActivityFolderClassification],
					"type":	"classification",
					"nik":"IsMainActivityFolderClassification",
					"value": undefined
				},
				"IsADocument": Assoc{
					"name":	[PAWD_PATCHES.IsADocumentClassification],
					"type":	"classification",
					"nik":"IsADocument",
					"value": undefined
				},
				"IsPurchaseRequisition": Assoc{
					"name":	[PAWD_PATCHES.IsPurchaseRequisition],
					"type":	"classification",
					"nik":"IsPurchaseRequisition",
					"value": undefined
				},
				"IsClassificationTypeActivitiesPreAward": Assoc{
					"name":	[PAWD_PATCHES.IsClassificationTypeActivitiesPreAward],
					"type":	"classification",
					"nik":"IsClassificationTypeActivitiesPreAward",
					"value": undefined
				},
				"IsClassificationCallOffNotice": Assoc{
					"name":	[PAWD_PATCHES.CallOffNotice],
					"type":	"classification",
					"nik":"CallOffNotice",
					"value": undefined
				}
			}
		};
		Dynamic		savedSettings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDPATCHES', 'constantsSettings' )
		if( savedSettings )
			Dynamic rS = Str.StringToValue( savedSettings )
			if( rS )
				Assoc	sSettings	= Assoc{
					"Constants" : rS
				}
				settings = sSettings
			end
		end
			
		return settings
	end
	
	public function Assoc getDeletedCategorySettings( Object prgCtx )
		Assoc		settings;
		Dynamic		savedSettings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDPATCHES', 'deleteCategorySettings' )
		if( savedSettings )
			Dynamic rS = Str.StringToValue( savedSettings )
			if( rS )	
				Assoc		sSettings	= Assoc{
					"ok" : true,
					"settings": rS
				}
				settings = sSettings
			else
				settings = Assoc{ "ok":false, "settings": Undefined }
			end
		else
			settings = Assoc{ "ok":false, "settings": Undefined }
		end
			
		return settings
	end
end
