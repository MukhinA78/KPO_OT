package PAWDATTRIBUTES::PatchedObjects

public object AttrData inherits LLIAPI::AttrObjects::AttrData  //PAWDATTRIBUTES::PatchedObjects::Patch 
	
	override script _DataToRecArray 
		function Assoc _DataToRecArray(
			Boolean		checkRequired = FALSE )
		
			Assoc		defIDAssoc
			Assoc		reportingLevels
			Assoc		result
			Assoc		rootData
			Assoc		rtnVal
			List		key
			List		keys
			RecArray	recs
			Record		rec
			String		errMsg
			
			Boolean		ok = TRUE
			Object		attrUtil = $LLIApi.AttrUtil
			Object		llAttributeSubsystem = $LLIApi.LLAttributeSubsystem
			
			
			//	Set up the recarray.
			
			if ( IsDefined( .fNoPermData ) )
			
				//	Simply use those data that the user doesn't have access to.
				
				recs = $LLIApi.RecArrayPkg.List2RecArray( .fNoPermData )
				
				//	Update the object id and version number which may have changed.
				
				for rec in recs
					rec.ID = .fID
					rec.VerNum = .fVerNum
				end
				
			else
			
				//	Create a brand new recarray.
				
				recs = RecArray.Create( {
											'ID',
											'VerNum',
											'DefID',
											'DefVerN',
											'AttrID',
											'AttrType',
											'CustomID',
											'EntryNum',
											'ParentKeyID',
											'KeyID',
											'ValInt',
											'ValReal',
											'ValDate',
											'ValStr',
											'ValLong'
										} )
			end
						
			//	Start with the .fData assoc.
			
			keys = Assoc.Keys( .fData )
			
			for key in keys
			
				//	Only do it if the user has the access to the definition.
				
				if ( IsDefined( .fDefinitions.( key ) ) )
				
					rootData = .fData.( key )
					
					// Get Attribute Reporting Level for all attributes in category
					result = $LLIAPI.AttrReportingUtils.GetAttrReportingLevelForCatID( .fPrgCtx, key[ 1 ] )
					
					if ( result.ok == TRUE )
						
						reportingLevels = result.reportingLevels
						
					else
						
						ok = FALSE
						errMsg = result.ErrMsg
						break 

					end

					//	Generate an assoc based on attribute id for fast lookup.
					
					defIDAssoc = attrUtil.GetDefAssocByID( .fDefinitions.( key ) )
				
					result = WalkData( 
									llAttributeSubsystem, 
									defIDAssoc, 
									key[ 1 ], 
									key[ 2 ], 
									rootData, 
									recs, 
									-1, 
									1, 
									1, 
									rootData.CustomID, 
									checkRequired,
									reportingLevels )
									
					if ( result.OK != TRUE )
						
						ok = FALSE
						errMsg = result.ErrMsg
						break
						
					end
				end
			end
			
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
				
			rtnVal.DataRecs = recs
		
			return( rtnVal )
		end
		
		
		//	The recursive function to traverse the tree and add records to
		//	the RecArray.
		
		function Assoc WalkData(
			Object		llAttributeSubsystem, 
			Assoc		defIDAssoc, 
			Integer		defID, 
			Integer		defVerN, 
			Assoc		dataAssoc,
			RecArray	recs,
			Integer		parentkeyId,
			Integer		keyId,
			Integer		entryNum, 
			Integer		customID, 
			Boolean		checkRequired,
			Assoc		reportingLevels )
		
			Assoc		defAssoc
			Assoc		result
			Assoc		rtnVal
			Dynamic		value
			Integer		i
			Integer		index
			Integer		key
			Integer		myKey
			List		keys
			List		rowData
			Object		llAttr
			String		errMsg
			String		regionName
			String		rootDefName
			
			Boolean		ok = TRUE
			
			
			if ( IsDefined( defIDAssoc.( dataAssoc.ID ) ) )
				
				defAssoc = defIDAssoc.( dataAssoc.ID )
				
				llAttr = llAttributeSubsystem.GetItem( defAssoc.Type )
				
			else
				
				ok = FALSE
				errMsg = [LLIAPI_LLAttrErr.EncounterDataWithoutAttributeDefinition]
				
			end
			
			if ( ok )
				
				if llAttr.fContainer
					
					for i = 1 to Length( dataAssoc.Values )
						
						myKey = keyId
						keyId += 1
						
						//	Only assign name for the first entry of the root assoc.
						
						if ( ( i == 1 ) && ( dataAssoc.ID == 1 ) )
							
							rootDefName = defAssoc.DisplayName
							
						else
							
							rootDefName = UNDEFINED
							
						end
								
						rowData = { 
									.fID, 
									.fVerNum, 
									defID, 
									defVerN, 
									dataAssoc.ID, 
									defAssoc.Type, 
									customID, 
									i, 
									parentkeyId, 
									myKey, 
									UNDEFINED, 
									UNDEFINED, 
									UNDEFINED, 
									rootDefName, 
									UNDEFINED }
									
						RecArray.AddRecord( recs, rowData )
					
						value = dataAssoc.Values[ i ]
						
						keys = Assoc.Keys( value )
						
						for key in keys
						
							result = WalkData( 
											llAttributeSubsystem, 
											defIDAssoc, 
											defID, 
											defVerN, 
											value.( key ), 
											recs, 
											myKey, 
											keyId, 
											i, 
											customID, 
											checkRequired,
											reportingLevels )
										
							if ( result.OK == TRUE )
								
								keyId = result.KeyID
								
							else
								
								ok = FALSE
								errMsg = result.ErrMsg
								break
								
							end
							
						end
						
					end
					
				else
		
					for i = 1 to Length( dataAssoc.Values )
					
						value = dataAssoc.Values[ i ]
						
						//	Check for required value.
						// OVERRIDE Start
						Integer		nodeVer = 1;
						DAPINODE 	node 
						if( IsDefined( defAssoc ) && IsDefined( defID ) && IsFeature( defAssoc, 'Type' ) && defAssoc.Type == 620 )
							if( Length( recs ) > 0 && recs[1] )
								Integer nodeID =  recs[1].ID
								node = DAPI.GetNodeByID( .fPrgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID );
								if( node && IsNotError( node ) )
									nodeVer = node.pVersionNum	
								end
							end			
												
							string sqlStr
							assoc exeRes
							Dynamic _val
							if isDefined(value)
								boolean isOldSchema = $KPODICTIONARIES.ChangeSchemaUtils.isOldSchemaValue( .fPrgCtx, value )
								if( isOldSchema ) 
									sqlStr = "select * from [PMEDocDictList] where [DocID] = " + Str.String( value ) + " and Version = " + Str.String( ( nodeVer > 0 ) ? nodeVer : 1 )
									exeRes = $SSCommon.Utils.execSQL(  .fPrgCtx, this, sqlStr );
									if( Length( exeRes.data ) > 0 )
										_val = exeRes.data[1].RecID
									end
									if ( checkRequired && defAssoc.Required && !llAttr.IsRequiredValue( .fPrgCtx, _val ) )
										ok = FALSE
										errMsg = Str.Format( [LLAPI_Message.IsRequiredField], defAssoc.DisplayName )
										break
									end
								else
									sqlStr = str.format("select * from [KPO_MDicts_Values] where [Value] = %1 and [RecordID] is not null and [RecordID] is not null",  value )
									exeRes = $SSCommon.Utils.execSQL(  .fPrgCtx, this, sqlStr );
									if( Length( exeRes.data ) > 0 )
										_val = exeRes.data[1].RecordID
									end
									if ( checkRequired && defAssoc.Required && !llAttr.IsRequiredValue( .fPrgCtx, _val ) )
										ok = FALSE
										errMsg = Str.Format( [LLAPI_Message.IsRequiredField], defAssoc.DisplayName )
										break
									end
								end
							end
						end
						//OVERRIDE END
						
						if ( checkRequired && defAssoc.Required && !llAttr.IsRequiredValue( .fPrgCtx, value ) )
						
							ok = FALSE
							errMsg = Str.Format( [LLAPI_Message.IsRequiredField], defAssoc.DisplayName )
							break
							
						else
						
							regionName = Str.Format( "Attr_%1_%2", defID, dataAssoc.ID )
							
							if ( ( reportingLevels.( regionName ) == $LLIAPI.AttrReportingUtils.fFULL_REPORTING ) ||
								( ( reportingLevels.( regionName ) == $LLIAPI.AttrReportingUtils.fNON_NULL_ONLY ) && ( IsDefined( value ) ) ) )
				
								//	Convert the value to a database value
								result = llAttr.ValueToDBValue( .fPrgCtx, defAssoc, value )
							
								if ( result.OK == TRUE )
									
									rowData = { 
												.fID, 
												.fVerNum, 
												defID, 
												defVerN, 
												dataAssoc.ID, 
												defAssoc.Type, 
												customID, 
												i, 
												parentkeyId, 
												UNDEFINED, 
												UNDEFINED, 
												UNDEFINED, 
												UNDEFINED, 
												UNDEFINED, 
												UNDEFINED }
										
									index = RecArray.AddRecord( recs, rowData )
									
									//	Assign value to the appropriate data field.
									
									switch result.DBType
									
										case StringType
											recs[ index ].ValStr = result.DBValue
										end
									
										case IntegerType
											recs[ index ].ValInt = result.DBValue
										end
										
										case RealType
											recs[ index ].ValReal = result.DBValue
										end
										
										case DateType
											recs[ index ].ValDate = result.DBValue
										end
										
										case 11		//	$AttrTypeStringMultiLine
											recs[ index ].ValLong = result.DBValue
										end
										
										case 680		//	PAWDATTRIBUTES_String_SAP_Manual_Select_Attr 
											recs[ index ].ValLong = result.DBValue
										end
										
										case 651		//	$AttrTypeStringMultiLine
											recs[ index ].ValLong = result.DBValue
										end
									end
									
								else
									
									ok = FALSE
									errMsg = result.ErrMsg
									break
									
								end
								
							end
							
						end
						
					end
					
				end
				
			end
			
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
				
			rtnVal.KeyID = keyID
			
			return( rtnVal )
		end
	endscript
	
	override script _ColumnValuesPut 
		function Assoc _ColumnValuesPut( RecArray dataRecs )
	
			Assoc		attributes
			Assoc		data				
			Assoc		rtnVal				
			Dynamic		apiError			
			Dynamic		attValue			
			Dynamic		checkVal	
			List		attrGroup		
			Object		llAttr				
			Record		rec					
			String		dataSourceID		
			String		errMsg				
	
			Boolean		ok = TRUE
			Integer		i = 1
			Integer		j = 1
			Object		attrUtil = $LLIApi.AttrUtil
			Object		prgCtx = .fPrgCtx
			Object		dbConnect = prgCtx.fDBConnect
			List		validAttrTypes = $LLIAPI.ColumnMetadataTypeSubsystem.GetKeys()
	
	
			// Iterate through all the data records and get the native value and then add the value
			// to the column table. The existing values will be cleared out before calling this script,
			// if necessary (in the case of an update to an existing category).
	
			for rec in dataRecs
	
				// Only support the types that we know about
	
				continueif ( ( rec.attrType in validAttrTypes ) == 0 )
	
				checkVal = $LLIAPI.LLAttributeSubsystem.GetValidItem( rec.attrType )
	
				if ( checkVal.ok != TRUE )
	
					continue
	
				end
				
				// only collect values if there is a column, because we might be fetching the category
				//	definition if there is a date and we don't want to do that if not required
				
				dataSourceID = ._GetDataSourceID( rec.defID, rec.attrID )
				
				if ( LLIAPI::ColumnUtil.IsNamedColumnPresent( prgCtx, dataSourceID ) != TRUE )
					
					continue
					
				end
	
				llAttr = checkVal.item
	
				// There are multiple possibilities for the native value, depending on the 
				// type of attribute.
	
				switch ( llAttr.fDataType )
	
					case StringType
						// PATCHED:
						if ( llAttr.fType == $AttrTypeStringMultiLine || llAttr.fType == $PAWDATTRIBUTES_String_SAP_Manual_Select_Attr )

							attValue = rec.valLong
	
						else
	
							attValue = rec.valStr
	
						end
	
					end
	
					case IntegerType
	
						attValue = rec.valInt
	
					end
	
					case BooleanType
	
						attValue = ( rec.ValInt == 1 )
	
					end
	
					case RealType
	
						attValue = rec.valReal
	
					end
	
					case DateType
						
						// for dates, we need to fetch the definition to check whether
						//	we need to include the time component in the column value
	
						attrGroup = {rec.DefID, rec.DefVerN}
						attributes = this.fDefinitions.( attrGroup )
						
						// definition is not cached so go get it. No need to check perms in this case
						if ( !IsDefined( attributes ))
							checkVal = attrUtil.AttrDefGet( prgCtx, rec.DefID, rec.DefVerN, TRUE )
				
							if ( checkVal.ok == TRUE )
							
								this.fDefinitions.( attrGroup ) = checkVal.definition
								attributes = checkVal.definition
							
							else
							
								ok = FALSE
								errMsg = checkVal.errMsg
								apiError = checkVal.apiError
								break
							
							end
						end
	
						if ( IsDefined( attributes ) && IsFeature( attributes, 'Children' ) )  
							
							attValue = Assoc.CreateAssoc()
							
							for i = 1 to Length( attributes.Children )
	
								// If the attribute is a Date Field
								if ( ( attributes.Children[i].Type == -7 ) && ( rec.AttrID == attributes.Children[i].ID ) && ( Type( rec.ValDate ) == DateType ) )
	
									attValue.valDate = rec.valDate
									attValue.timeField = attributes.Children[i].TimeField
									break;
	
								// If the attribute is in a Set
								elseif ( attributes.Children[i].Type == -18 )
	
									for j = 1 to length( attributes.Children[i].Children )
	
										if ( ( attributes.Children[i].Children[j].Type == -7 ) && ( rec.AttrID == attributes.Children[i].Children[j].ID ) && ( Type( rec.ValDate ) == DateType ) )
	
											attValue.valDate = rec.valDate
											attValue.timeField = attributes.Children[i].Children[j].TimeField
											break;
	
										end 
										
									end
									
									if ( Length( attValue ) > 0 )
	
										break;
	
									end
	
								end
	
							end
	
						else
	 
							attValue = rec.valDate
	
						end
	
						if ( Length( attValue ) == 0 )
	
							attValue = rec.valDate
	
						end
	
					end
	
				end
	
				if ( !Assoc.IsKey( data, dataSourceID ) )
	
					data.( dataSourceID ) = Assoc.CreateAssoc()
					data.( dataSourceID ).id = rec.id
					data.( dataSourceID ).values = {}
	
				end
	
				data.( dataSourceID ).values = { @data.( dataSourceID ).values, attValue }
	
			end
	
			if ( dbConnect.StartTrans() == TRUE )
	
				//
				// Do not delete all column values if .fDefID is defined (the dataID of a category). 
				// If .fDefID is defined, DBGet() will only get the info for that category, and no other.
				// If there are other columns using other categories' attributes as datasources, they will 
				// end up with blank values after _ColumnValuesPut concludes.
				//
				// By not deleting all column values if .fDefID is defined, the data in the other columns is 
				// preserved, while the column(s) associated with the category defined by .fDefID get overwritten.
				//
	
				if ( !.fNewCreation && IsUndefined( .fDefID ) )
	
					checkVal = ._ColumnValuesDelete()
	
					if ( checkVal.ok != TRUE )
	
						ok = FALSE
						errMsg = checkVal.errMsg
						apiError = checkVal.apiError
	
					end
	
				end
	
				if ( ok )
	
					//
					// Set the column utils into bulk "mode" 			
					//
					$LLIAPI.ColumnUtil.StartBulkAdd( prgCtx, .fID )
	
					// data will only contain attributes that have a mapped column,
					// 	which is checked in above loop
					for dataSourceID in Assoc.Keys( data )
	
						checkVal = $LLIAPI.ColumnUtil.SetColumnValueList(
									  prgCtx,
									  dataSourceID,
									  data.( dataSourceID ).id,
									  data.( dataSourceID ).values )
	
						if ( checkVal.ok != TRUE )
	
							ok = FALSE
							errMsg = checkVal.errMsg
							apiError = checkVal.apiError
	
							break
	
						end
	
					end
	
				end
	
				if ( ok )
	
					checkVal = $LLIAPI.ColumnUtil.EndBulkAdd( prgCtx )
	
					if ( checkVal.ok != TRUE )
	
						ok = FALSE
						errMsg = checkVal.errMsg
						apiError = checkVal.apiError
	
					end
	
				end
	
				if ( dbConnect.EndTrans( ok ) != TRUE )
	
					ok = FALSE
					errMsg = [LLIAPI_ERRMSG.UnableToEndTransaction]
	
				end
	
			else
	
				ok = FALSE
				errMsg = [LLIAPI_ERRMSG.UnableToStartTransaction_]
	
			end
	
			rtnVal.ok = ok
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
	
			return rtnVal
	
		end
	endscript		
			
			
	override script CheckAnyRequired	
		function Assoc CheckAnyRequired(\
			Dynamic		checkContext = UNDEFINED )
		
			Assoc		defIDAssoc
			Assoc		result
			Assoc		rootData
			Assoc		rtnval
			List		key
			String		anyRequiredMsg
			String		errMsg
			
			Boolean		anyRequired = FALSE
			Boolean		ok = TRUE
			Integer		customID = UNDEFINED
			List		attrGroup = UNDEFINED
			List		keys = Assoc.Keys( .fData )
			Object		attrUtil = $LLIApi.AttrUtil
			Object		llAttributeSubsystem = $LLIApi.LLAttributeSubsystem
			
			
			//	Setup for selective data to check.
			
			if IsDefined( checkContext )		
				if Type( checkContext ) == ListType		
					attrGroup = checkContext				
				elseif Type( checkContext ) == IntegerType			
					customID = checkContext
				end
			end
			
			//	For each root data assoc, walk down and look for undefined values for
			//	required attributes.
			
			if ok
				for key in keys
				
					//	Only do it if the user has the access to the definition.
					
					if IsDefined( .fDefinitions.( key ) )				
						rootData = .fData.( key )					
						//	Do it selectively.
						
						if ( IsUndefined( customID ) && IsUndefined( attrGroup ) ) || \
						   ( IsDefined( customID ) && rootData.CustomID == customID ) || \
						   ( IsDefined( attrGroup ) && ( key == attrGroup ) )
						
							rootData = .fData.( key )
													
							//	Generate an assoc based on attribute id for fast lookup.
							
							defIDAssoc = attrUtil.GetDefAssocByID( .fDefinitions.( key ) )					
							result = WalkData( \
											llAttributeSubsystem, \
											defIDAssoc, \
											rootData )
											
							if !result.OK
								ok = FALSE
								rtnval = result
								break
							else
								anyRequired = result.AnyRequired
								anyRequiredMsg = result.AnyRequiredMsg
								
								if anyRequired
									break
								end
							end
						end
					end
				end
			end
			
			if IsUndefined( rtnval.OK )
				rtnval.OK = ok
				rtnval.ErrMsg = errMsg
				
				rtnval.AnyRequired = anyRequired
				rtnval.AnyRequiredMsg = anyRequiredMsg
			end
		
			return rtnval
		end
		
		//	The recursive function to traverse the tree and add records to
		//	the RecArray.
		
		function Assoc WalkData(\
			Object		llAttributeSubsystem, \
			Assoc		defIDAssoc, \
			Assoc		dataAssoc )
		
			Assoc		defAssoc
			Assoc		result
			Assoc		rtnval
			Dynamic		value
			Integer		i
			Integer		key
			List		keys
			Object		llAttr
			String		anyRequiredMsg
			String		errMsg
		
			Boolean		anyRequired = FALSE
			Boolean		ok = TRUE
			
			
			if IsUndefined( defIDAssoc.( dataAssoc.ID ) )
				ok = FALSE
				errMsg = [LLIAPI_LLAttrErr.EncounterDataWithoutAttributeDefinition]
			else
				defAssoc = defIDAssoc.( dataAssoc.ID )
				
				llAttr = llAttributeSubsystem.GetItem( defAssoc.Type )
			end
			
			if ok
				if llAttr.fContainer
					for i = 1 to Length( dataAssoc.Values )
						value = dataAssoc.Values[ i ]
						keys = Assoc.Keys( value )
						for key in keys
							result = WalkData( \
											llAttributeSubsystem, \
											defIDAssoc, \
											value.( key ) )
										
							if !result.OK
								ok = FALSE
								rtnval = result
								break
							else
								anyRequired = result.AnyRequired
								anyRequiredMsg = result.AnyRequiredMsg
								if anyRequired
									break
								end
							end
						end
						if anyRequired
							break
						end
					end
				else
					//Dynamic		wsettings = $Warehousedocs.Utils.getSettings( .fPrgCtx )
					//integer catID
					for i = 1 to Length( dataAssoc.Values )
						value = dataAssoc.Values[ i ]
						//	Check for undefined value for a required attribute.
						list _keys = assoc.keys( .fDefinitions )
						dynamic _key
						list catKeys
						string currentCatName
						if( length( assoc.keys( defIDAssoc ) ) > 0 )
							currentCatName = defIDAssoc.( assoc.keys( defIDAssoc )[1] ).DisplayName//defAssoc.setName
						else
							break
						end
						
						for _key in _keys
							if( .fDefinitions.( _key ).DisplayName == currentCatName )
								break
							end 
						end
						catKeys = _key //assoc.keys( .fDefinitions )[1]
						//catID = catKeys[1]
						switch defAssoc.Type
							case 600
								anyRequired = false
								/*if ( catID == wsettings.fWarehouseCategoryId && defAssoc.DisplayName == "Document Type" ) 
									if ( value )
										anyRequired = false
									else
										anyRequired = true
										anyRequiredMsg = "Fill required attibutes!"
									end
								else*/
									if ( defAssoc.Required && !llAttr.IsRequiredValue( .fPrgCtx, value ) )
										anyRequired = TRUE
										anyRequiredMsg = Str.Format( [LLIAPI_LLAttrMsg.ThereAreRequiredFieldsIn1], defIDAssoc.( 1 ).DisplayName )
										break
									end
								//end
								break 
							end
							case 620
								
								list old_v = this.fData.( catKeys ).Values[1].( dataAssoc.ID ).Values
								list new_v = { $KPODICTIONARIES.Utils.generateUniqueMValue() }
								this.fData.( catKeys ).Values[1].( dataAssoc.ID ).Values = new_v
								$KPODictionaries.MultyUtils.setValueByValue( .fPrgCtx, new_v[1], old_v[1] )
								value = new_v[1]
								Integer nodeVer = 1
								boolean isOldSchema = false
								String  sqlStr
								Dynamic exeRes, _val
								if isDefined(value)
									isOldSchema = $KPODICTIONARIES.ChangeSchemaUtils.isOldSchemaValue( .fPrgCtx, value )
									if( isOldSchema )
										sqlStr = "select * from [PMEDocDictList] where [DocID] = " + Str.String( value ) + " and Version = " + Str.String( ( nodeVer > 0 ) ? nodeVer : 1 )
										exeRes = $SSCommon.Utils.execSQL(  .fPrgCtx, this, sqlStr );
										if( Length( exeRes.data ) > 0 )
											_val = exeRes.data[1].RecID
										end
										if ( defAssoc.Required && !llAttr.IsRequiredValue( .fPrgCtx, _val ) )
											anyRequired = TRUE
											anyRequiredMsg = Str.Format( [LLIAPI_LLAttrMsg.ThereAreRequiredFieldsIn1], defIDAssoc.( 1 ).DisplayName )
											break
										end
									else
										sqlStr = str.format("select * from [KPO_MDicts_Values] where [Value] = %1 and [Value] is not null and [RecordID] is not null",  value )
										exeRes = $SSCommon.Utils.execSQL(  .fPrgCtx, this, sqlStr );
										if( Length( exeRes.data ) > 0 )
											_val = exeRes.data[1].RecordID
										end
										if ( defAssoc.Required && !llAttr.IsRequiredValue( .fPrgCtx, _val ) )
											anyRequired = TRUE
											anyRequiredMsg = Str.Format( [LLIAPI_LLAttrMsg.ThereAreRequiredFieldsIn1], defIDAssoc.( 1 ).DisplayName )
											break
										end
									end
								end
							end
							default
								//if ( catID == wsettings.fWarehouseCategoryId ) 
									
								//	if( value )
										//anyRequired = false
								//	else
								//		anyRequired = true
								//	end
								//else
									if ( defAssoc.Required && !llAttr.IsRequiredValue( .fPrgCtx, value ) )
										anyRequired = TRUE
										anyRequiredMsg = Str.Format( [LLIAPI_LLAttrMsg.ThereAreRequiredFieldsIn1], defIDAssoc.( 1 ).DisplayName )
										break
									end
								//end
							end
						end
					end
				end
			end
			if IsUndefined( rtnval.OK )
				rtnval.OK = ok
				rtnval.ErrMsg = errMsg
				rtnval.AnyRequired = anyRequired
				rtnval.AnyRequiredMsg = anyRequiredMsg
			end
			
			return rtnval
		end
	endscript
end
