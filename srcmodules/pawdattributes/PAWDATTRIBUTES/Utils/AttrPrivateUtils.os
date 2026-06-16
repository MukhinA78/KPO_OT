package PAWDATTRIBUTES::Utils

public object AttrPrivateUtils inherits PAWDATTRIBUTES::PAWDAttributesRoot
	
	function Assoc setRegValueToDB( object prgCtx, 
									integer objID, 
									integer parentID, 
									integer cacheID, 
									string value )
		Assoc	ret
		if( objID )
			ret = .regByObjID( prgCtx, objID, value )
		else
			ret = .regByParentID( prgCtx, parentID, cacheID, value )
		end
		return ret
	end
	
	function Assoc regByParentID( Object prgCtx, Integer parentID = 0, Integer cacheID = 0, String value = '' )
		Assoc		ret = Assoc{ "ok": true, "value": true, "errMsg": "", "doRename": false }
		Boolean 	go = false, doRename = false
		Dynamic		parentNode, attrData, attrDefData, cat, attr, attrDef
		List		defineDocCategories
		Assoc		status
		if( parentID )
			if( value )
				if( cacheID )
					parentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, parentID )
					if( IsNotError( parentNode ) )
						go = true
					else
						ret = Assoc{ "ok": false, "value": false, "errMsg": "Can not get node by objID", "doRename": false }
					end
				else
					ret = Assoc{ "ok": false, "value": false, "errMsg": [PAWDATTRIBUTES_HTML_LABEL.NotCacheIDXLATEMsg], "doRename": false }
				end
			else
				ret = Assoc{ "ok": false, "value": false, "errMsg": [PAWDATTRIBUTES_HTML_LABEL.NotValueIDXLATEMsg], "doRename": false }
			end
		else
			ret = Assoc{ "ok": false, "value": false, "errMsg": [PAWDATTRIBUTES_HTML_LABEL.NotParentIDXLATEMsg], "doRename": false }
		end
		if( go )
			go = false
			status = $LLIApi.CacheUtil.Load( prgCtx, cacheID )
			if( status.ok )
				defineDocCategories = Assoc.Keys( status.objectValue.categoryFrame.fDefinitions ) 
				attrData			= status.objectValue.categoryFrame.fData
				attrDefData			= status.objectValue.categoryFrame.fDefinitions
				go = true
			else
				ret = Assoc{ "ok": false, "value": false, "errMsg": status.errMsg, "doRename": false }
			end
		end
		if( go )
			for cat in defineDocCategories
				for attr in attrData.( cat ).values[1]
					for attrDef in attrDefData.( cat ).Children
						if( attrDef.ID == attr.ID )
							if( attrDef.Type == $PAWDATTRIBUTES_String_Document_Number_Attr )
								Integer i
								if( IsFeature( attrDef, 'RenameDocument' ) && attrDef.RenameDocument && value )
									doRename = true
								end
								for( i = 1; i<=Length( attrData.( cat ).values[1].( attr.ID ).Values ); i+=1 )
									Integer L = Length( value )
									if( attrDef.Length >= L )
										attrData.( cat ).values[1].( attr.ID ).Values[i] = value
									else
										go = false
										ret = Assoc{ "ok": false, "value": false, "errMsg":[PAWDATTRIBUTES_HTML_LABEL.exceedsAttrLengthXLATEMsg], "doRename": false }
									end
								end
							end
						end
						if( doRename || !go )
							break
						end
					end
					if( doRename || !go )
						break
					end
				end
				if( doRename || !go )
					break
				end
			end
		end
		if( go )
			status.objectValue.categoryFrame.fData = attrData 
			if( doRename )
				value = $PAWDATTRIBUTES.Utils.getNewRegNodeName( prgCtx, parentID, value )
				status.objectValue.name = value
				status.objectValue.Document1Create.name = value
				
				if( isFeature( status.objectValue, 'name_en' ) )
					status.objectValue.name_en = value
				end
				if( isFeature( status.objectValue, 'name_en_US' ) )
					status.objectValue.name_en_US = value
				end
				if( isFeature( status.objectValue, 'name_ru' ) )
					status.objectValue.name_ru = value
				end
				if( isFeature( status.objectValue, 'name_ru_RU' ) )
					status.objectValue.name_ru_RU = value
				end
			end
			status = $LLIApi.CacheUtil.Update( prgCtx, cacheID, status.objectValue )
			if( status.ok )
				ret = Assoc{ "ok": true, "value": value, "errMsg": "", "doRename": doRename }
			else
				ret = Assoc{ "ok": false, "value": false, "errMsg": status.errMsg, "doRename": false }
			end
		end
		return ret
	end
	function Assoc regByObjID( Object prgCtx, Integer objID, String value )
		Assoc		ret = Assoc{ "ok": true, "value": true, "errMsg": "", "doRename": false }
		Dynamic		webNode, llnode, attrData, attrDefData, defineDocCategories, cat, attr, attrDef, updateNode,
					node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, objID )
		Assoc		nodeData
		Integer		parentID
		Boolean		go = false, doRename = false
		if( objID )
			if( value )
				if( IsNotError( node ) )
					go = true
				else
					ret = Assoc{ "ok": false, "value": false, "errMsg": "Can not get node by objID", "doRename": false }
				end
			else
				ret = Assoc{ "ok": false, "value": false, "errMsg": [PAWDATTRIBUTES_HTML_LABEL.NotValueIDXLATEMsg], "doRename": false }
			end
		else
			ret = Assoc{ "ok": false, "value": false, "errMsg": [PAWDATTRIBUTES_HTML_LABEL.NotObjIDXLATEMsg], "doRename": false }
		end
		if( go )		
			go = false
			webNode = $WebNode.WebNodes.GetItem( node.pSubType )
			if( IsNotError( webNode ) )
				llnode = WebNode.LLNode()
				if( IsError( llnode ) )
					ret = Assoc{ "ok": false, "value": false, "errMsg": "Can not get llnode by objID = " + Str.String( node.pID ), "doRename": false }
				else
					go = true
				end
			else
				ret = Assoc{ "ok": false, "value": false, "errMsg": "Can not get webnode by objID = " + Str.String( node.pID ), "doRename": false }
			end
		end
		if( go )	
			go = false
			nodeData = llnode.NodeCategoriesGet( node )
			if( nodeData.OK )
				attrData			= nodeData.AttrData
				attrDefData			= nodeData.AttrData.fDefinitions
				defineDocCategories	= nodeData.AttrData.AttrGroupList()
				go = true
			else
				ret = Assoc{ "ok": false, "value": false, "errMsg": "Can not get attrs data for object objID = " + Str.String( node.pID ), "doRename": false }
			end
		end
		if( go )		
			for cat in defineDocCategories
				for attr in attrData.fData.( cat ).values[1]
					for attrDef in attrDefData.( cat ).Children
						if( attrDef.ID == attr.ID )
							if( attrDef.Type == $PAWDATTRIBUTES_String_Document_Number_Attr )
								Integer i
								if( IsFeature( attrDef, 'RenameDocument' ) && attrDef.RenameDocument && value )
									doRename = true
								end
								for( i = 1; i<=Length( attrData.fData.( cat ).values[1].( attr.ID ).Values ); i+=1 )
									Integer L = Length( value )
									if( attrDef.Length >= L )
										attrData.fData.( cat ).values[1].( attr.ID ).Values[i] = value
									else
										go = false
										ret = Assoc{ "ok": false, "value": false, "errMsg":[PAWDATTRIBUTES_HTML_LABEL.exceedsAttrLengthXLATEMsg], "doRename": false }
									end
								end
							end
						end
						if( doRename || !go )
							break
						end
					end
					if( doRename || !go )
						break
					end
				end
				if( doRename || !go )
					break
				end
			end
		end
		if ( go )
			parentID = node.pParentID
			updateNode = llnode.NodeCategoriesUpdate ( node, attrData )
			if ( updateNode.OK )
				// set [PAWDDocNumbers]
				string	_number = value[ length( value ) - 3 : length( value ) ],
						_fullNumber = value, sqlMrg ,
						sqlStrDateNow = Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M" )
				dapinode parentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, parentID )
				
				sqlMrg = "SET LOCK_TIMEOUT 180000 SET TRANSACTION ISOLATION LEVEL REPEATABLE READ BEGIN TRANSACTION "
				sqlMrg += " declare @maxNum [bigint]; "  
				sqlMrg += " UPDATE regNumBlock SET DateTime = SYSDATETIMEOFFSET(); "
				sqlMrg += " merge [PAWDDocNumbers] as target "
				sqlMrg += "	using (select " + Str.String( parentID ) + " as FolderID, " + Str.String( node.pID )+ " as NodeID ) as source "
				sqlMrg += "	on ( target.FolderID = source.FolderID and target.NodeID = source.NodeID ) "
				sqlMrg += "	when matched then update set Number = " + _number + ", FullNumber = '" + _fullNumber + "' "
				sqlMrg += "	when not matched then insert ( [FolderID], [FolderName], [NodeID], [Number], [FullNumber], [RegDate] ) "
				sqlMrg += "	values ( " + Str.String( parentID ) + ", N'" + parentNode.pName + "', " + Str.String( node.pID ) + ", " + _number + ", '" + _fullNumber + "', '" + sqlStrDateNow + "' ); "
				sqlMrg += " COMMIT TRANSACTION;"
				
				ret = $SSCommon.Utils.execSQL( prgCtx, this, sqlMrg, false )
				if( doRename )
					Dynamic l
					Assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, node.pID )
					Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, node.pID )
					Assoc newNames
					value = $PAWDATTRIBUTES.Utils.getNewRegNodeName( prgCtx, parentID, value, node.pID )
					if ( nodeRetInfo.ok == true && multilingualName.ok == true)
						for l in Assoc.Keys( multilingualName.names )
							newNames.( l ) = value
						end
						updateNode = llnode.NodeRename( node, newNames )
					else
						updateNode = llnode.NodeRename( node, value )
					end
				end
				ret = Assoc{ "ok": true, "value": value, "errMsg": "", "doRename": doRename }
			else
				ret = Assoc{ "ok": true, "value": value, "errMsg": updateNode.errMsg, "doRename": doRename }
			end
		end
		return ret
	end
	
	function Assoc checkUnique( Object prgCtx, integer objID, integer parentID, string value )
		
		Assoc		ret = Assoc{ "ok": true, "value": true, "errMsg": "" }
		String		sqlCheck =	"select count(*) from [PAWDDocNumbers] " +
								"where FolderID=%1 and [NodeID] !=%2 " +
								"and UPPER(FullNumber)=UPPER(N'" + value + "')"
		Dynamic		res, node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, objID )
		boolean 	go = false
		
		if( objID && !parentID )
			if( value )
				if( IsNotError( node ))
					parentID = node.pParentID
					go = true
				else
					ret = Assoc{ "ok": false, "value": false, "errMsg": "Can not get node by objID" }
				end
			else
				ret = Assoc{ "ok": false, "value": false, "errMsg": [PAWDATTRIBUTES_HTML_LABEL.NotValueIDXLATEMsg] }
			end
		elseif( objID && parentID )
			if( value )
				go = true
			else
				ret = Assoc{ "ok": false, "value": false, "errMsg": [PAWDATTRIBUTES_HTML_LABEL.NotValueIDXLATEMsg] }
			end
		else
			ret = Assoc{ "ok": false, "value": false, "errMsg": [PAWDATTRIBUTES_HTML_LABEL.NotObjIDXLATEMsg] }
		end
		
		if( go )
			sqlCheck = Str.Format( sqlCheck, parentID, objID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlCheck )
			if( res.ok )
				if( res.data[1][1] == 0 )
					ret = Assoc{ "ok": true, "value": true, "errMsg": "" }
				else
					ret = Assoc{ "ok": true, "value": false, "errMsg": [PAWDATTRIBUTES_HTML_LABEL.ValueAlreadyAssignedXLATEMsg] }
				end
			else
				ret = Assoc{ "ok": false, "value": false, "errMsg": res.errMsg }
			end
		end
		return ret
	end
	
	public function Dynamic putRecordToPAWDMailContractLogData( Object prgCtx, String typ, String message )
		Assoc		ret
		message		= Str.ReplaceAll( message, "'", "''")
		typ		= Str.ReplaceAll( typ, "'", "''")
		String		sqlStr = "insert into [PAWDMailContractLog]( Type, Message, LogDate ) values ( "
		sqlStr += "N'" 
		sqlStr += ( typ )?typ:""
		sqlStr += "', "
		sqlStr += "N'" 
		sqlStr += ( message ) ? message : ""
		sqlStr += "', " 
		
		sqlStr += " :A1 )"
		ret	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true, {Date.Now() } )
		return ret
	end
	
	public function List ComDefSpecsSubclass()
		List	specs
		specs = { \
			{ "settingsRoleIsActive", BooleanType, FALSE }, \
			{ "settingsClassIsActive", BooleanType, FALSE }, \
			{ "settingsForRoles", StringType, TRUE },\
			{ "settingsForClass", StringType, TRUE }
		}
		return specs
	end
	
	public function Assoc ComDefNewUpdateSubclass( 	Assoc	defAssoc, Dynamic	info )
		
		if IsFeature( info, 'settingsForRoles' )
			defAssoc.settingsForRoles = info.settingsForRoles
		else
			defAssoc.settingsForRoles = "[]"
		end	
		if IsFeature( info, 'settingsForClass' )
			defAssoc.settingsForClass = info.settingsForClass
		else
			defAssoc.settingsClassIsActive = "[]"
		end
		
		if IsFeature( info, 'settingsRoleIsActive' )
			defAssoc.settingsRoleIsActive = info.settingsRoleIsActive
		else
			defAssoc.settingsRoleIsActive = false
		end
		if IsFeature( info, 'settingsClassIsActive' )
			defAssoc.settingsClassIsActive = info.settingsClassIsActive
		else
			defAssoc.settingsClassIsActive = false
		end
		return defAssoc
	end
	
	public function Assoc ComDefSubclassAttrCreate2( Assoc info, Record	request )
		
		if IsFeature( request, 'settingsForRoles' )
			info.settingsForRoles = request.settingsForRoles
		end	
		if IsFeature( request, 'settingsForClass' )
			info.settingsForClass = request.settingsForClass
		end
		if ( IsFeature( request, 'settingsClassIsActive' ) && request.settingsClassIsActive == 'on' )
			info.settingsClassIsActive = true
		else
			info.settingsClassIsActive = false
		end	
		if ( IsFeature( request, 'settingsRoleIsActive' ) && request.settingsRoleIsActive == 'on' )
			info.settingsRoleIsActive = true
		else
			info.settingsRoleIsActive = false
		end
		return info
	end
end