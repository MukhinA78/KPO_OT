package KPOHR::Utils

public object MigrateUtils inherits KPOHR::KpohrRoot
	
	function assoc getBinderFIOData( \
		object prgCtx, 
		DAPINODE binderNode, 
		integer binderCatID, 
		integer binderPersonAttrID, 
		integer binderPersonFullNameFieldID )
		
		
		dynamic llBinder = $LLIApi.LLNodeSubsystem.GetItem( binderNode.pSubType )
		if( isError( llBinder ) )
			return assoc{ "ok":false, "errMsg": Error.ErrorToString( llBinder ) }
		end
		
		assoc BinderNodeData = llBinder.NodeCategoriesGet( binderNode )
		if( !BinderNodeData.ok )
			return assoc{ "ok":false, "errMsg": BinderNodeData.errMsg }
		end

		object binderAttrData = BinderNodeData.AttrData
		list   binderCategoriesList = binderAttrData.AttrGroupList()
		dynamic attrData = binderAttrData.fData
		dynamic attrDefinitions = binderAttrData.fDefinitions
		dynamic child
		integer personRecordID
		for child in attrDefinitions.( binderCategoriesList[1] ).Children
			if( child.ID == binderPersonAttrID )
				//child.CurrentPrimaryKey 
				//child.DictionaryTableName
				//child.DictionaryID
				personRecordID = attrData.( binderCategoriesList[1] ).Values[1].( child.ID ).Values[1]
				break
			end
		end
		
		if( !personRecordID )
			return assoc{ "ok" : true, "data" : undefined }
		end
		
		dynamic recordValue = .getDictionaryRecordValue( prgCtx, child.DictionaryID, binderPersonFullNameFieldID, personRecordID )
		
		if( isError( recordValue ) || !isDefined( recordValue ) )
			return assoc{ "ok" : true, "data" : undefined }
		end	
		
		assoc values = .parseFIO(recordValue)
							
		return assoc{ "ok" : true, "data" : values }
	end
	
	function assoc parseFIO(String value)
		list nameParts = str.Elements( value, ' ' )
			
		string firstName, lastName, patronymic
		
		if( length( nameParts ) == 3 )
			firstName = nameParts[2]
			lastName = nameParts[1]
			patronymic = nameParts[3]
		elseif( length( nameParts ) == 2 )
			firstName = nameParts[2]
			lastName = nameParts[1]
			patronymic = ''
		else
			firstName = '-'
			lastName = value
			patronymic = ''
		end
		
		
		return Assoc{	"firstName":firstName, 	"lastName":lastName, "patronymic":patronymic }
	end
	
	function assoc getDataRemainingBinders( object prgCtx )
		
		assoc ret
		dynamic params = $KPOHR.SettingsUtils.getOldDataMigrateSettings( prgCtx )
		if( !params.ok )
			return params
		end
		dynamic srcFolder_ID = params.data.srcFolder_ID
				
		string sqlStm = "select distinct top 2000 dt.DataID B_DataID from DTree dt " + \
						"left join KPO_Binders_TO_Workspaces_History h on h.BinderID = dt.DataID " + \
						"left join DTreeAncestors a on a.AncestorID = dt.DataID and abs(a.DataID) <> abs(dt.DataID) " + \
						"where dt.SubType = 31066 and  dt.ParentID = %1 and h.BinderID is null and dt.Deleted = 0 " + \// and dt.Name like '%%[0-9]%%'
						"and a.DataID is not null"
		sqlStm = str.format( sqlStm, srcFolder_ID )
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStm )
		if( !ret.ok )
			return ret
		end
		ret = assoc{"ok":true, "errMsg":"", 
			"data": ret.data }
		return ret
	end
	
	function assoc getDifferenceDataAfterMigrate( object prgCtx )
		assoc ret
		dynamic params = $KPOHR.SettingsUtils.getOldDataMigrateSettings( prgCtx )
		if( !params.ok )
			return params
		end
		dynamic srcFolder_ID = params.data.srcFolder_ID
		string sqlStm = "with changeData( DataID/*, Name*/ ) " + 
			"as ( " +
			"select distinct top 2000 abs(dt.DataID) DataID/*, dt.Name*/ from DTreeAncestors a " +
			"left join HR_Persons_Before_Update_001 os on os.DataID = a.DataID " +
			"left join DTree dt on dt.DataID = a.DataID " +
			"where " +
			"	a.AncestorID = %1 " + 
			"	and (dt.ModifyDate != os.ModifyDate or os.DataID is null ) " +
			"	and dt.DataID is not null " +
			") " +
			"select c.*, dt.SubType from changeData c " +
			"left join DTree dt on dt.DataID = c.DataID " +
			"where OwnerID = -2000 and dt.SubType = 31066"
		sqlStm = str.format( sqlStm, srcFolder_ID )
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStm )
		if( !ret.ok )
			return ret
		end
		
		ret = assoc{"ok":true, "errMsg":"", "data": ret.data } 
		return ret
	end
	
	function assoc getDataAfterSAPMigration( object prgCtx )
		
		assoc ret
		dynamic params = $KPOHR.SettingsUtils.getOldDataMigrateSettings( prgCtx )
		if( !params.ok )
			return params
		end
		dynamic dstCategoryID = params.data.dstCategoryID,
				dstEmployeeNumberAttrID = params.data.dstEmployeeNumberAttrID,
				//dstFirstNameAttrID = params.data.dstFirstNameAttrID,
				//dstLastNameAttrID = params.data.dstLastNameAttrID,
				//dstPatronymicAttrID = params.data.dstPatronymicAttrID,
				dstFolder_ID = params.data.dstFolder_ID,
				srcFolder_ID = params.data.srcFolder_ID
		integer binderCatID = params.data.srcCategoryID
		integer binderPersonAttrID = params.data.srcKeyPersonAttrID
				
		string sqlStm = "declare @TempTable001 table(	Name NVarchar(Max), DataID BigInt INDEX IX NONCLUSTERED, EmplNumber BigInt INDEX IX1 NONCLUSTERED ); " + \ 
						"WITH SAP_Created( Name, DataID, EmplNumber ) " + \ 
						"as " + \ 
						"( " + \ 
						"	select dt.Name, dt.DataID, lla1.ValInt as EmplNumber from DTree dt " + \  
						"	left join (select DefID, ID, AttrID, VerNum, ValInt from LLAttrData ) lla1 on lla1.ID = dt.DataID and lla1.DefID = %1  and lla1.VerNum = ( ( select max(lll.VerNum) from LLAttrData lll where lll.ID = lla1.ID and lll.DefID = lla1.DefID and lll.AttrID = lla1.AttrID  ) ) " + \ 
						//"	left join (select DefID, ID, AttrID,  max(VerNum) VerNum, ValStr from LLAttrData group by DefID, ID, AttrID, ValStr) lla2 on lla2.ID = dt.DataID and lla2.DefID = %1 " + \ 
						//"	left join (select DefID, ID, AttrID,  max(VerNum) VerNum, ValStr from LLAttrData group by DefID, ID, AttrID, ValStr) lla3 on lla3.ID = dt.DataID and lla3.DefID = %1 " + \ 
						//"	left join (select DefID, ID, AttrID,  max(VerNum) VerNum, ValStr from LLAttrData group by DefID, ID, AttrID, ValStr) lla4 on lla4.ID = dt.DataID and lla4.DefID = %1 " + \ 
						"	where " + \ 
						"		dt.ParentID = %5 and dt.SubType = 848 and dt.DataID > 0 and dt.Deleted = 0 " + \ 
						"		and lla1.AttrID = %2 /*Employee number*/ " + \ 
						//"		and lla2.AttrID = %3 /*First Name*/ " + \ 
						//"		and lla3.AttrID = %4 /*Last Name*/ " + \ 
						//"		and lla4.AttrID = %5 /*Patronymic*/ " + \ 
						") " + \ 
						"insert into @TempTable001( Name, DataID, EmplNumber ) select Name, DataID, EmplNumber from SAP_Created; " + \ 
						
						"select distinct s.DataID WS_DataID, dt.DataID B_DataID/*, s.Name WSName, dt.Name BinderName*/  from @TempTable001 s " + \ 
						"left join KPO_HR_Persons_Main p on p.Attr_EmployeeNumber = s.EmplNumber " + \
						"left join (select DefID, ID, AttrID, VerNum, ValInt from LLAttrData) llaB on llaB.ValInt = p.Attr_RecordID and llaB.DefID = %3 and llaB.AttrID = %4  and llaB.VerNum = ( select max(lll.VerNum) from LLAttrData lll where lll.ID = llaB.ID and lll.DefID = llaB.DefID and lll.AttrID = llaB.AttrID and lll.ValInt = p.Attr_RecordID ) " + \
						"left join DTree dt on dt.DataID = llaB.ID " + \ 
						"left join KPO_Binders_TO_Workspaces_History h on h.BinderID = dt.DataID " + \
						"where dt.DataID > 0  and dt.Deleted = 0 and dt.ParentID = %6 and ( h.Status = 0 or h.Status is null )"
		sqlStm = str.format( sqlStm, dstCategoryID, dstEmployeeNumberAttrID, binderCatID, binderPersonAttrID, dstFolder_ID, srcFolder_ID )
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStm )
		if( !ret.ok )
			return ret
		end
		ret = assoc{"ok":true, "errMsg":"", 
			"data": ret.data[2] }
		return ret
	end
	
	function assoc mergeAttrs( object prgCtx, integer WSDataID, integer BinderDataID, assoc settings )
		if( !settings.ok )
			return settings
		end
		
		dynamic wsNode, binderNode
		wsNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, WSDataID )
		if( isError( wsNode ) )
			return assoc{ "ok":false, "errMsg": Error.ErrorToString( wsNode ) }
		end
		binderNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, BinderDataID )
		if( isError( binderNode ) )
			return assoc{ "ok":false, "errMsg": Error.ErrorToString( binderNode ) }
		end
		
		dynamic llWS = $LLIApi.LLNodeSubsystem.GetItem( wsNode.pSubType )
		if( isError( llWS ) )
			return assoc{ "ok":false, "errMsg": Error.ErrorToString( llWS ) }
		end
		dynamic llBinder = $LLIApi.LLNodeSubsystem.GetItem( binderNode.pSubType )
		if( isError( llBinder ) )
			return assoc{ "ok":false, "errMsg": Error.ErrorToString( llBinder ) }
		end
		
		assoc WSNodeData = llWS.NodeCategoriesGet( wsNode )
		if( !WSNodeData.ok )
			return assoc{ "ok":false, "errMsg": WSNodeData.errMsg }
		end
		assoc BinderNodeData = llBinder.NodeCategoriesGet( binderNode )
		if( !BinderNodeData.ok )
			return assoc{ "ok":false, "errMsg": BinderNodeData.errMsg }
		end
		
		object wsAttrData = WSNodeData.AttrData
		list   wsCategoriesList = wsAttrData.AttrGroupList()
		
		object binderAttrData = BinderNodeData.AttrData
		list   binderCategoriesList = binderAttrData.AttrGroupList()
		
		// create attribute map to avoid unnecessary cycles
		
		list	settingsAttrsMap = settings.data.attrsMap
		integer i = 1
		assoc	neededWSAttrMap = Assoc.createAssoc()
		for( i = 1; i <= Length( settingsAttrsMap ); i+=1 )
			dynamic at = settingsAttrsMap[ i ]
			neededWSAttrMap.( at.dstAttrID ) = at
		end
		 
		// Add Value to neededAttrMap
		list wsCat = wsCategoriesList[1], binderCat, binderCatTmp
		for binderCatTmp in binderCategoriesList
			if(  settings.data.srcCategoryID == binderCatTmp[1]	)
				binderCat = binderCatTmp
				break
			end
		end
		
		if Length(binderCat) == 0
			// not found category
			return assoc{"ok":true}
		end
		dynamic attr
				
		for attr in wsAttrData.fData.( wsCat ).values[1]
			
			if( attr.ID in assoc.keys( neededWSAttrMap ) )
				//neededWSAttrMap.( attr.ID ).srcAttrID
				if( isFeature( neededWSAttrMap, attr.ID ) && isDefined( neededWSAttrMap.( attr.ID ) ) && isDefined( neededWSAttrMap.( attr.ID ).srcAttrID ) \
					&& isFeature( binderAttrData, 'fData' ) && isDefined( binderAttrData.fData ) \
					&& isFeature( binderAttrData.fData, binderCat ) && isDefined( binderAttrData.fData.( binderCat ) ) \
					&& isFeature(binderAttrData.fData.( binderCat ), 'values' ) && isDefined( binderAttrData.fData.( binderCat ).values ) && Length( binderAttrData.fData.( binderCat ).values ) > 0 \
					&& isFeature( binderAttrData.fData.( binderCat ).values[1], neededWSAttrMap.( attr.ID ).srcAttrID ) && isDefined( binderAttrData.fData.( binderCat ).values[1].( neededWSAttrMap.( attr.ID ).srcAttrID ) ) \
					&& isFeature( binderAttrData.fData.( binderCat ).values[1].( neededWSAttrMap.( attr.ID ).srcAttrID ), 'Values' ) && isDefined( binderAttrData.fData.( binderCat ).values[1].( neededWSAttrMap.( attr.ID ).srcAttrID ).Values )
				)
					dynamic values = binderAttrData.fData.( binderCat ).values[1].( neededWSAttrMap.( attr.ID ).srcAttrID ).Values
					neededWSAttrMap.( attr.ID ).( 'Values' ) = values
				end
			end 
		end
		
		// Fill WS attrs
		boolean wsChanged = false
		for attr in wsAttrData.fData.( wsCat ).values[1]
			
			if( attr.ID in assoc.keys( neededWSAttrMap ) )
				dynamic wsAttrValues = wsAttrData.fData.( wsCat ).values[1].( attr.ID ).Values
				dynamic binderAttrValues = neededWSAttrMap.( attr.ID ).( 'Values' )
				assoc newData = .updateAttrValue( prgCtx, binderAttrValues, wsAttrValues, neededWSAttrMap.( attr.ID ) )
				if( newData.ok && newData.values )
					wsChanged = true
					// if new values is not empty
					if( newData.values && newData.values[1] )
						wsAttrData.fData.( wsCat ).values[1].( attr.ID ).Values = newData.values
					end
				end
			end
		end
		if( wsChanged )
			assoc res = llWS.NodeCategoriesUpdate ( wsNode, wsAttrData )
			return assoc{"ok":res.ok,"errMsg":res.errMsg}
		end
		return assoc{"ok":true}
	end
	script updateAttrValue
		
		function assoc updateAttrValue( object prgCtx, list binderAttrValues, list wsAttrValues, assoc settingsDef )
			integer srcDictID,srcDictFieldID,srcRecordID
			dynamic recordValue, srcRecordValue
			if( settingsDef.dstAttrID in {31, 32} )
				echo( 123 )
			end
			if( 	settingsDef.srcAttrType in { 10058, 630, -7, 13 } \		//Date
					&& \
					settingsDef.dstAttrType in { 10058, 630, -7, 13 } ) 	//Date
				
				return assoc{ "ok" : true, "values" : binderAttrValues }
			elseif( settingsDef.srcAttrType in { 641, 640, 642, 615, 614, 2, 12, 14, 19 } \	//(indeger) documentlink, integer, SecurityTemplate, user, UserOfGroup
					&& \
					settingsDef.dstAttrType in { 641, 640, 642, 615, 614, 2, 12, 14, 19 } )	//(indeger) documentlink, integer, SecurityTemplate, user, UserOfGroup
				
				return assoc{ "ok" : true, "values" : binderAttrValues }
			elseif( settingsDef.srcAttrType in { 670, 5 } \ //(boolean)
					&& \
					settingsDef.dstAttrType in { 670, 5 } )	//(boolean)
					
				return assoc{ "ok" : true, "values" : binderAttrValues }	
			elseif( settingsDef.srcAttrType in { 680, 652, 651, 11 } \ //(long string) StringMultiLine, StringClassificationPath, StringMultiLine
					&& \
					settingsDef.dstAttrType in { 680, 652, 651, 11 } )	//(long string) StringMultiLine, StringClassificationPath, StringMultiLine
					
				return assoc{ "ok" : true, "values" : binderAttrValues }
			elseif( settingsDef.srcAttrType in { 660, 650, 616, 691, 690, -1, 10, 10888 } \ //(string) SAPRequestStringField, string, StringPopup, SystemName, docnumber
					&& \
					settingsDef.dstAttrType in { 660, 650, 616, 691, 690, -1, 10, 10888 } )	//(string) SAPRequestStringField, string, StringPopup, SystemName, docnumber
				
				return assoc{ "ok" : true, "values" : binderAttrValues }
			elseif( settingsDef.srcAttrType in { 600 } \	//(dictionary)
					&& \
					settingsDef.dstAttrType in { 600 } )	//(dictionary)
				boolean fieldIsNotExist = ( !isFeature( settingsDef, "dstDictFieldID" ) )
				if( settingsDef.srcDictId && settingsDef.dstDictId && fieldIsNotExist )
					if( isDefined( binderAttrValues[1] ) && Type( binderAttrValues[1] ) == IntegerType ) 
						return assoc{ "ok" : true, "values" : IsDefined(binderAttrValues[1]) ?  {binderAttrValues[1] * 1.0}: binderAttrValues} //convert To Real, I know it is very strange, but it doesn't work any other way
					else
						return assoc{ "ok" : true, "values" : IsDefined(binderAttrValues[1]) ?  {binderAttrValues[1] }: binderAttrValues}
					end
				elseif( settingsDef.srcDictFieldID && settingsDef.dstDictFieldID && settingsDef.dstDictFieldID )
					
					srcDictID = settingsDef.srcDictId
					srcDictFieldID = settingsDef.srcDictFieldID
					integer dstDictID = settingsDef.dstDictId
					integer dstDictFieldID = settingsDef.dstDictFieldID
					srcRecordID = binderAttrValues[1]
					dynamic dstRecordID
					
					if( isUndefined( srcRecordID ) || srcRecordID < 0 )
						return assoc{ "ok" : true, "values" : undefined }
					end
					
					srcRecordValue = .getDictionaryRecordValue( prgCtx, srcDictID, srcDictFieldID, srcRecordID ) 
					if( settingsDef.dstDictId == 47011 && settingsDef.dstDictFieldId == 50104 )
						switch srcRecordValue
							case "DE"
								srcRecordValue = "10"
							end
							case "PC"
								srcRecordValue = "12"
							end
							case "EA"
								srcRecordValue = "13"
							end
							case "SC"
								srcRecordValue = "_C"
							end
							case "G"
								srcRecordValue = "_G"
							end
						end
					end
					//KPC Mechanical Supervisor, Reservoir Engineer Well Intervention, Development Engineer, Reservoir Modelling Engineer, Training & Development Manager    
					dstRecordID =.getDictionaryRecordID( prgCtx, dstDictID, dstDictFieldID, srcRecordValue )
					if( !dstRecordID )
						//do insert new record to dictionary
						//bad idea//dstRecordID = insertNewRecord( prgCtx, dstDictID, dstDictFieldID, srcRecordValue )
					end
					
					return assoc{ "ok" : true, "values" : { dstRecordID } }
				else
					return assoc{ "ok" : true, "values" : undefined }
				end
			elseif( settingsDef.srcAttrType in { 600 } \									//(dictionary)
					&& \
					settingsDef.dstAttrType in { 660, 650, 616, 691, 690, -1, 10, 10888 } )	//(string) SAPRequestStringField, string, StringPopup, SystemName, docnumber
					
					srcDictID = settingsDef.srcDictId
					srcDictFieldID = settingsDef.srcDictFieldID
					srcRecordID = binderAttrValues[1]
					if( isUndefined( srcRecordID ) || srcRecordID < 0 )
						return assoc{ "ok" : true, "values" : undefined }
					end
					recordValue = .getDictionaryRecordValue( prgCtx, srcDictID, srcDictFieldID, srcRecordID )
					return assoc{ "ok" : true, "values" : { Str.Trim( ( recordValue && recordValue != 'NULL' ) ? recordValue : '' ) } }
			elseif( settingsDef.srcAttrType in { 600 } \									//(dictionary)
					&& \
					settingsDef.dstAttrType in { 641, 640, 642, 615, 614, 2, 12, 14, 19 } )	//(integer) documentlink, integer, SecurityTemplate, user, UserOfGroup
					
					srcDictID = settingsDef.srcDictId
					srcDictFieldID = settingsDef.srcDictFieldID
					srcRecordID = binderAttrValues[1]
					if( isUndefined( srcRecordID ) || srcRecordID < 0 )
						return assoc{ "ok" : true, "values" : undefined }
					end
					recordValue = .getDictionaryRecordValue( prgCtx, srcDictID, srcDictFieldID, srcRecordID )
					return assoc{ "ok" : true, "values" : { recordValue * 1.0} } //convert to real
			elseif( settingsDef.srcAttrType in { 600 } \									//(dictionary)
					&& \
					settingsDef.dstAttrType in { 10058, 630, -7, 13 } )	//Date
					
					srcDictID = settingsDef.srcDictId
					srcDictFieldID = settingsDef.srcDictFieldID
					srcRecordID = binderAttrValues[1]
					if( isUndefined( srcRecordID ) || srcRecordID < 0 )
						return assoc{ "ok" : true, "values" : undefined }
					end
					recordValue = .getDictionaryRecordValue( prgCtx, srcDictID, srcDictFieldID, srcRecordID )
					return assoc{ "ok" : true, "values" : { recordValue } }
			elseif( settingsDef.srcAttrType in { 620 } \	//(m dictionary)
					&& \
					settingsDef.dstAttrType in { 620 } )	//(m dictionary)
				
				if( settingsDef.srcDictId == settingsDef.srcDictId )
					$KPODICTIONARIES.MultyUtils.deleteMValues( prgCtx,  wsAttrValues[1] )
					$KPODICTIONARIES.MultyUtils.setValueByValue( prgCtx, wsAttrValues[1], binderAttrValues[1], settingsDef.srcDictId )
					return assoc{ "ok" : true, "values" : undefined }
				else
					return assoc{ "ok" : true, "values" : undefined }
				end
			elseif( settingsDef.srcAttrType in { 600 } \	//(dictionary)
					&& \
					settingsDef.dstAttrType in { 632 } )	//(string popup key/text)
					
				srcDictID = settingsDef.srcDictId
				srcDictFieldID = settingsDef.srcDictFieldID
				srcRecordID = binderAttrValues[1] 
				if( isUndefined( srcRecordID ) || srcRecordID < 0 )
					return assoc{ "ok" : true, "values" : undefined }
				end
				srcRecordValue = .getDictionaryRecordValue( prgCtx, srcDictID, srcDictFieldID, srcRecordID )
				if( Str.Locate( srcRecordValue, 'Expat') > 0 )
					return assoc{ "ok" : true, "values" : {'E'} }//'X'
				elseif( Str.Locate( srcRecordValue, 'Student') > 0 )
					return assoc{ "ok" : true, "values" : {'S'} }
				else
					return assoc{ "ok" : true, "values" : {''} }
				end
				
			elseif( settingsDef.srcAttrType in { 652 } \ //(classification path)
					&& \
					settingsDef.dstAttrType in { 632 } )	// (string popup key/text)
					
				if( Length( binderAttrValues ) > 0 && isDefined( binderAttrValues[1] ) )
					
					if( Str.Locate( binderAttrValues[1], 'Expat') > 0 )
						return assoc{ "ok" : true, "values" : {'E'} }//'X'
					elseif( Str.Locate( binderAttrValues[1], 'Student') > 0 )
						return assoc{ "ok" : true, "values" : {'S'} }
					else
						return assoc{ "ok" : true, "values" : {''} }
					end
				elseif( Length( wsAttrValues ) > 0 && isDefined( wsAttrValues[1] ) )
				
					return assoc{ "ok" : true, "values" : wsAttrValues }
				end
				return assoc{ "ok" : true, "values" : {''} }
			end
			
			return assoc{"ok":true, "values":undefined}
		end
		
		function integer insertNewRecord( object prgCtx, integer dictID, integer fieldID, dynamic recordValue )
			
			string	dTableName,
					sqlIns = "insert into [%1] ( [Attr_SapKey], [%2] ) values ( N'old_ot_dat', N'%3' ) select scope_identity() as 'identity'",
					sqlGetGridAttrs	=	"select an.AttrName as DisplayAttrName, da.* from PMEDocs_DictionariesAttrs as da " + \
										"left join PMEDocs_AttrNames as an on da.ID = an.ID " + \
										"where da.DictId = %2 and da.IsAPrimaryKey = 0 and an.languageCode = N'%1' order by da.DisplayOrder asc",
					actualLocale = $KPODICTIONARIES.Utils.GetUserLocale( prgCtx )
			assoc fieldsData = $KPODICTIONARIES.Utils.GetDictionaryFields( prgCtx, dictID )
			if( !fieldsData.ok )
				return undefined
			end
			
			assoc headData = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData( prgCtx, dictID )
			if( !headData.ok )
				return undefined
			end
			
			sqlGetGridAttrs		= str.format( sqlGetGridAttrs, actualLocale, dictID )	
			assoc dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlGetGridAttrs, false )
			if( !( dbResults.ok && Length( dbResults.data ) > 0 ) )
				return undefined
			end
			
			recarray dictAtributes = dbResults.data
			boolean dictAttrIsFind = false
			dynamic item
			for item in dictAtributes
				
				if( item.ID != fieldID )
					continue
				else
					dictAttrIsFind = true
					break
				end
			end
			
			if( !dictAttrIsFind )
				return undefined
			end
			
			string fieldName = item.InternalAttrName
			
			dTableName = headData.DictHeader.('_en_US').TableName
			//pk = headData.DictHeader.('_en_US').pK
			sqlIns = str.format( sqlIns, dTableName, fieldName, str.trim( recordValue ) )
			dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlIns, true )
			if( dbResults.ok && length( dbResults.data ) > 0 )
				return dbResults.data[2][1].identity
			end
			return undefined
		end
	endscript
	
	function dynamic getDictionaryRecordID( object prgCtx, integer dictID, integer fieldID, dynamic recordValue )
		
		Dynamic	dbResults, DictAtributes, DictValues, item
		
		string	dTableName, 
				sqlGetGridAttrs	=	"select an.AttrName as DisplayAttrName, da.* from PMEDocs_DictionariesAttrs as da " + \
									"left join PMEDocs_AttrNames as an on da.ID = an.ID " + \
									"where da.DictId = %2 /*and da.IsAPrimaryKey = 0*/ and an.languageCode = N'%1' order by da.DisplayOrder asc",
				actualLocale = $KPODICTIONARIES.Utils.GetUserLocale( prgCtx )
		
		assoc fieldsData = $KPODICTIONARIES.Utils.GetDictionaryFields( prgCtx, dictID )
		if( !fieldsData.ok )
			return undefined
		end
		
		assoc headData = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData( prgCtx, dictID )
		string pk 
		
		if( !headData.ok )
			return undefined
		end
		
		dTableName = headData.DictHeader.('_en_US').TableName
		pk = headData.DictHeader.('_en_US').pK
		
		sqlGetGridAttrs		= str.format( sqlGetGridAttrs, actualLocale, dictID )	
		dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlGetGridAttrs, false )
		if( !( dbResults.ok && Length( dbResults.data ) > 0 ) )
			return undefined
		end
		
		DictAtributes = dbResults.data
		boolean dictAttrIsFind = false
		for item in DictAtributes
			
			if( item.ID != fieldID )
				continue
			else
				dictAttrIsFind = true
				break
			end
		end
		
		if( !dictAttrIsFind )
			return undefined
		end
		
		string fieldName = item.InternalAttrName
		string sqlGetGridValues
		if( item.InternalDataType == 'LongString' || item.InternalDataType == 'String' )
			sqlGetGridValues	=	"select [%2] pk from [%1] where RTRIM(LTRIM([%3])) = N'%4'" 
			sqlGetGridValues	= str.format( sqlGetGridValues, dTableName, pk, fieldName, str.trim( recordValue ) )
			dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlGetGridValues )
		else
			sqlGetGridValues	=	"select [%2] pk from [%1] where [%3] = :A1"
			sqlGetGridValues	= str.format( sqlGetGridValues, dTableName, pk, fieldName ) 
			dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlGetGridValues, false, { recordValue } )
		end
		
		
		if( dbResults.ok && Length( dbResults.data ) > 0 )
			DictValues = dbResults.data[1].("pk")
			return DictValues
		elseif( !dbResults.ok )		
			return undefined
		else
			return undefined
		end
		
		return undefined
	end
	
	function dynamic getDictionaryRecordValue( object prgCtx, integer dictID, integer fieldID, integer recordID )
		
		Dynamic				fieldValue, dbResults, DictAtributes, DictValues, item, dNode
		
		Integer				countAttrs = 0
		
		string	dTableName, 
				sqlGetGridValues	=	"select * from [%1] where [%2] = %3",
				sqlGetGridAttrs	=	"select an.AttrName as DisplayAttrName, da.* from PMEDocs_DictionariesAttrs as da " + \
									"left join PMEDocs_AttrNames as an on da.ID = an.ID " + \
									"where da.DictId = %2 and da.IsAPrimaryKey = 0 and an.languageCode = N'%1' order by da.DisplayOrder asc",
				actualLocale = $KPODICTIONARIES.Utils.GetUserLocale( prgCtx )
		
		assoc fieldsData = $KPODICTIONARIES.Utils.GetDictionaryFields( prgCtx, dictID )
		if( !fieldsData.ok )
			return undefined
		end
		
		assoc headData = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData( prgCtx, dictID )
		string pk 
		
		if( !headData.ok )
			return undefined
		end
		
		dTableName = headData.DictHeader.('_en_US').TableName
		pk = headData.DictHeader.('_en_US').pK		
		
		sqlGetGridAttrs		= str.format( sqlGetGridAttrs, actualLocale, dictID )
		sqlGetGridValues	= str.format( sqlGetGridValues, dTableName, pk, recordID )
		dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlGetGridAttrs, false )
		if( !( dbResults.ok && Length( dbResults.data ) > 0 ) )
			return undefined
		end
		
		countAttrs = Length( dbResults.data )
		DictAtributes = dbResults.data
		
		dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlGetGridValues )
		if( dbResults.ok && Length( dbResults.data ) > 0 )
			DictValues = dbResults.data
		elseif( !dbResults.ok )		
			return undefined
		else
			return undefined
		end
		
		for item in DictAtributes
			
			if( item.ID != fieldID )
				continue
			end 
			if ( Type( DictValues[ 1 ].( item.InternalAttrName ) ) == IntegerType ) 
				if( item.InternalDataType == 'ObjectRef' )
					dNode = DAPI.GetNodeByID( prgCtx.fDSession.fSession, DictValues[ 1 ].( item.InternalAttrName ) )
					if IsDefined ( dNode ) && IsNotError ( dNode )
						//fieldValue	= "<a href='#' title='" + [KPODICTIONARIES.OpenObjectXLATEMsg] + "' onclick='window.open( """ + Str.Format( '%1?func=ll&objId=%2&objAction=browse&NextUrl=',.Url(), DictValues[ 1 ].( item.InternalAttrName ) ) + """, ""_blank"", ""toolbar=no, scrollbars=yes, resizable=yes, top=50, left=50, width=800, height=600"" )' >" + dNode.pNAME + " </a>"
						fieldValue	= dNode.pNAME
					else						
						fieldValue	= Str.ValueToString( DictValues[ 1 ].( item.InternalAttrName ) )
					end
				else					
					fieldValue	= DictValues[ 1 ].( item.InternalAttrName )
				end
			else
				if( item.InternalDataType == 'LongString' )
					if ( countAttrs > 2 && item.AttrDisplayType ==0)
						fieldValue	= "\n" + DictValues[ 1 ].( item.InternalAttrName )
						fieldValue	= Str.ReplaceAll( fieldValue, "\n", "</br>" )
					else
						fieldValue	= "\n" + DictValues[ 1 ].( item.InternalAttrName )
						fieldValue	= Str.ReplaceAll( fieldValue, "\n", "" )
					end
				elseif( item.InternalDataType == 'date' )
					fieldValue	= DictValues[ 1 ].( item.InternalAttrName )
				else
					fieldValue	= DictValues[ 1 ].( item.InternalAttrName )
				end	
			end
			
			return fieldValue
		end
		
		return undefined
	end
	
	function assoc copyContent( object prgCtx, integer WSDataID, integer BinderDataID, assoc settings )
		assoc retVal = assoc{"ok":true, "errMsg":""}
		boolean isErrors = false
		if( !settings.ok )
			return settings
		end
		assoc dbRes
		dynamic wsNode, binderNode, newNode
		wsNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, -WSDataID )
		if( isError( wsNode ) ) 
			//.putToHistory( prgCtx, BinderDataID, WSDataID, "", 0, "copyContent with erros: " + Error.ErrorToString( wsNode ) )
			retVal.ok = false
			retVal.errMsg = "WS: " + Error.ErrorToString( wsNode )
			return retVal
		end
		binderNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, -BinderDataID )
		if( isError( binderNode ) )
			//.putToHistory( prgCtx, BinderDataID, WSDataID, "", 0, "copyContent with erros: " + Error.ErrorToString( binderNode ) )
			retVal.ok = false
			retVal.errMsg = "Binder: " + Error.ErrorToString( binderNode )
			return retVal
		end
		dynamic child
		list children = DAPI.ListSubNodes( binderNode )
		
		if ( IsDefined( children ) && IsNotError( children ) )
		
			for child in children
				isErrors = false
				
				string sqlCheck = "select DataID from [DTree] where ABS(ParentID) = ABS(:A1) and Name = :A2 and Deleted = 0"
				//sqlCheck = str.format( sqlCheck, wsNode.pID, child.pName)
				dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlCheck, false, {wsNode.pID, child.pName} )
				if( dbRes.ok && length( dbRes.data ) == 0 )
					
					prgCtx.fDbConnect.StartTrans()
					
					newNode = DAPI.CopyNode( child, wsNode,  DAPI.COPY_NODE, child.pName )
					if IsError( newNode )
						
						isErrors = true
						retVal.ok = false
						retVal.errMsg = "CopyNode: " + str.format("Error copying %1 to %2", child.pID, wsNode.pID )
						//.putToHistory( prgCtx, BinderDataID, WSDataID, "", 0, "copyContent: " + str.format("Error copying %1 to %2", child.pID, wsNode.pID ) )
					else
						
						dynamic wsAttrsNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, WSDataID ) 
						integer nodeID = newNode.pID
						newNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
						dynamic llnew = $LLIApi.LLNodeSubsystem.GetItem( newNode.pSubType )
						assoc newNodeData = llnew.NodeCategoriesGet( newNode )
						//
						dynamic llws = $LLIApi.LLNodeSubsystem.GetItem( wsAttrsNode.pSubType )
						assoc wsNodeData = llws.NodeCategoriesGet( wsAttrsNode )
						object wsAttrData = wsNodeData.AttrData
						if( isFeature( wsAttrData, 'fData' ) )
							newNodeData.AttrData.fData = wsAttrData.fData
							newNodeData.AttrData.fDefinitions = wsAttrData.fDefinitions
						end
						dynamic res = llnew.NodeCategoriesUpdate ( newNode, newNodeData.AttrData )
			
						if !res.ok
							isErrors = true
							retVal.ok = false
							retVal.errMsg = "copyContent-Update attrs: " + res.errMsg
							//.putToHistory( prgCtx, BinderDataID, WSDataID, "", 0, "copyContent-Update attrs: " + res.errMsg )
						else
							res = $KPOHR.MigrateUtils.mergeAttrs( prgCtx, newNode.pID, child.pID, settings )
							.putToDocsHistory( prgCtx, child.pID, nodeID, 1, "success" )
						end
					end
					
					prgCtx.fDBConnect.EndTrans( !isErrors )
					
				end
			end		
		end
		//if( isErrors )
		//	.putToHistory( prgCtx, BinderDataID, WSDataID, "", 0, "copyContent with erros. " )
		//	return assoc{"ok":false}
		//else
			//retVal.ok = true
			return retVal
		//end
	end
	
	function putToHistory( object prgCtx, integer binderID, integer WSID, string BinderName, integer Status, string Message )
		string sqlStr = "insert into [KPO_Binders_TO_Workspaces_History] ( [BinderID], [WSID], [BinderName], [Status], [Message] ) " + \
						"values (%1, %2, N'%3', %4, N'%5' )"
		sqlStr = str.format( sqlStr, binderID, WSID, BinderName, Status, Str.ReplaceAll(Message, "'", '"'))
		$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
	end
	
	function putToDocsHistory( object prgCtx, integer binderDocID, integer WSDocID, integer Status, string Message )
		string sqlStr = "insert into [KPO_B_TO_WS_Docs_History] ( [BinderDocID], [WSDocID], [Status], [Message] ) " + \
						"values (%1, %2, %3, N'%4' )"
		sqlStr = str.format( sqlStr, binderDocID, WSDocID, Status, Message)
		$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
	end
	
	function assoc justNodeCategoriesUpdate(object prgCtx, dynamic node)
		if Type(node) == IntegerType
			node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, node )
			if IsError(node)
				return assoc{"ok":false, "errMsg":Str.String(node)}
			end
		end
		Assoc res
		dynamic llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		res = llnode.NodeCategoriesGet( node )
		if res.ok
			Dynamic attrData = res.attrData
			res = llnode.NodeCategoriesUpdate( node, attrData )
		end
		String stmt = "insert KPO_HR_WSUpdateLog (nodeID, status, message) values (:A1, :A2, :A3)"
		Dynamic dbResult = $SSCommon.Utils.execSQL( prgCtx, this, stmt, false, {node.pID, res.ok?1:0, res.errMsg})
		if !dbResult.ok
			echo(Str.String(dbResult))
		end
		
		return res
	end
end
