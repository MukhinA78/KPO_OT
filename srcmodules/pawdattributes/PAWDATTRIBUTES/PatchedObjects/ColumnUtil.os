package PAWDATTRIBUTES::PatchedObjects

public object ColumnUtil inherits LLIAPI::ColumnUtil //PAWDATTRIBUTES::PatchedObjects::Patch //
	
	//private object objectAttrData = LLIAPI::ColumnUtil
	
	override script GetDataSourceTypeCharSize 
		function Integer GetDataSourceTypeCharSize( \
			Frame dataSource )
		
			Integer	typeCharSize = 64
			
			//
			// Check for dataSource custom type char size. Some objects may not have this feature, 
			// so we need to check if it exists ( e.g: categories ).
			// At this time, only 255 chars is allowed as a custom size.
			//
			if ( IsDefined( dataSource ) && 
				IsFeature( dataSource, 'fCharSize255' ) &&
				dataSource.fCharSize255 == TRUE )
				
					typeCharSize = 255
			end
			Integer		dataType = dataSource.GetDataType().fDataType
			switch( dataType )
					
				case 600
					typeCharSize = 512
				end
				case 641
					typeCharSize = 512
				end
				case 650
					typeCharSize = 512
				end
				case 651
					typeCharSize = 512
				end
				case 710
					typeCharSize = 4000 
				end
			end
			return typeCharSize
		end 
	endscript
		
	override script EndBulkAdd
		/*
		* This script submits the content of the local structure, if it has data associated 
		* with it.  See script StartBulkAdd 
		*
		* @param {Object} prgCtx
		* @param {Boolean} isCreate				TRUE if it is about creation of nodes, FALSE otherwise.
		*
		* @return {Assoc}
		* @returnFeature {Boolean} ok			FALSE if an error occurred, TRUE otherwise
		* @returnFeature {String} errMsg		Error message, if an error occurred
		* @returnFeature {Dynamic} apiError		Application error, if applicable
		*
		* @public
		*/
		// PATCH: Truncate long strings
		function Assoc EndBulkAdd(\	
			Object 		prgCtx,
			Boolean		isCreate = FALSE )
			
			Assoc		rtnVal			
			Dynamic		apiError		
			Dynamic		columnBulkRecord
			Dynamic 	dbAPI
			Dynamic		dbResult		
			Integer		i				
			Integer		keyLen			
			List		keys			
			List		paramsList		
			List		valueList		
			Record		bulkRecord		
			String		errMsg			
			String		keyStr			
			String		stmt			
			String		tableName		
			String		updateValueStr	
			String		valueStr		
	
			Boolean		ok				 = TRUE
			Object		dbConnect		 = prgCtx.fDBConnect
			Integer		offset			 = ( dbConnect.IsSQLite() || dbConnect.IsHANA() ) ? 0 : 1
			Boolean		isPostgres		 = dbConnect.IsPostgreSQL()
	
	
			
			//
			// look for setting in the program session
			//
			columnBulkRecord = prgCtx.GetSessionProperty( .fColumnBulkRecordName )
			
			if ( IsDefined( columnBulkRecord ) ) 
			
				if ( columnBulkRecord.refCount > 0 ) 
				
					columnBulkRecord.refCount -= 1	
				end
				
				//
				// if refcount is zero, start the merge operation, otherwise save the setting back to 
				// the program session
				//
				if ( columnBulkRecord.refCount == 0 ) 
				
					if ( Length( Assoc.Keys( columnBulkRecord.HasData ) ) > 0 )
		
						if ( dbConnect.StartTrans() ) 
					
							for tableName in { .fFilterTableName, .fDisplayTableName }
				
								//
								// Does this set of data have rows to add to the system
								//
								if ( columnBulkRecord.HasData.( tableName ) ) 
					
									bulkRecord = columnBulkRecord.( tableName )  
	
									if ( isCreate )
	
										paramsList = {}
										valueList = {}
										keys = RecArray.FieldNames( bulkRecord )
	
										for i = 1 to Length( keys )
	
											paramsList = { @paramsList, Str.Format( ":A%1", Str.String( i ) ) }
											valueList = { @valueList, bulkRecord.( keys[ i ] ) }
	
										end
	
										stmt = Str.Format(
												  "INSERT INTO %1 ( %2 ) VALUES ( %3 )",
												  tableName,
												  Str.Join( keys, ", " ),
												  Str.Join( paramsList, ", " ) )
	
									else
										// PATCHED:
										stmt = "select inf.COLUMN_NAME, inf.CHARACTER_MAXIMUM_LENGTH " + \
											" from INFORMATION_SCHEMA.COLUMNS inf where lower(inf.TABLE_NAME) = lower( N'%1' ) " + \
 											" AND inf.CHARACTER_MAXIMUM_LENGTH > 0 and inf.DATA_TYPE = 'nvarchar'"
										stmt = Str.Format(stmt, tableName)
										dbResult = CAPI.Exec( dbConnect.fConnection, stmt )
										Assoc columnsLength = assoc{}
										if ( Length( dbResult ) > 0 )
											Record colRec
											for colRec in dbResult
												columnsLength.(colRec.COLUMN_NAME) = colRec.CHARACTER_MAXIMUM_LENGTH
											end
											
										else
											EchoWarn( "ColumnUtil.EndBulkAdd: Failed to get columns information in table %2", tableName )
										end
										
 										// PATCH end
										
										//
										// Add the dataID for the initial select
										//
										valueList = { bulkRecord.DataID }
				
										//
										// Get the list of candidate keys to insert 
										//
										keys = RecArray.FieldNames( bulkRecord ) 
										
										//
										// Get the list of fields and convert them from list of 
										// strings to a string of comma delimited column names
										//
										keyLen = Length ( keys )
		
											keyStr = Str.Catenate( keys, ',' )[ : -2 ]
											updateValueStr = ""
											for i = 2 to keyLen
											
												if ( columnBulkRecord.HasData.( keys[i] ) )
												
													if ( Length( updateValueStr ) > 0 )														
														updateValueStr += ", "
													end
												
												if ( isPostgres )
													updateValueStr += Str.Format( "%1 = EXCLUDED.%2", keys[i], keys[i] )
												else
													updateValueStr += Str.Format( "a.%1 = :A%2", keys[i], Str.String( offset + i ) )
												end
													
													//
													// add the values for the update clause 
													//
													//PATCHED:
													if isDefined(bulkRecord.( keys[i] )) && Type(bulkRecord.( keys[i] )) == StringType												
														if Assoc.IsKey(columnsLength, keys[i]) && length(bulkRecord.( keys[i] )) > columnsLength.(keys[i])
															bulkRecord.( keys[i] ) = bulkRecord.( keys[i] )[:(columnsLength.(keys[i])-3)] + "..."
														end														
													end
													valueList = { @valueList, bulkRecord.( keys[i] )}
												end
											end
						
											offset += i
						
											//
											// Make the string that defines the parameters being used
											// in this format, ":A1,:A2,..."
											//
											valueStr = ""
											offset = offset
											
											for i = 1 to Length( keys )
						
												if ( i > 1 )
						
													valueStr += ", "
												end
												
												valueStr += Str.Format( ":A%1", offset + i )
												if ( isPostgres )
													
													// need to add explicit casts to the target type for the CTE
													// below.  See if we can glean it based on the type given.
													if ( IsDefined( bulkRecord.( keys[i] ) ) )
		
													dbAPI = DBWIZAPI::Utility.GetAPI( dbConnect.fConnection )
														valueStr += dbAPI.GetValueSuffix( bulkRecord.( keys[i] ) )
													
													else
														
														// undefined - query the type for the column, since 
														// PostgreSQL requires us to cast NULL values to the
														// correct type too (unfortunately).
														dbResult = CAPI.Exec( dbConnect.fConnection,
															"SELECT data_type FROM information_schema.columns WHERE table_name " +
																"= lower( :A1 ) AND column_name = lower( :A2 )",
															tableName, keys[i] )
		
														if ( Length( dbResult ) > 0 )
		
															valueStr += "::" + Str.Elements( dbResult[1][1], " " )[1]
														else
		
															EchoWarn( "Failed to get column type for %1 in table %2 for upsert CTE: " +
																	"will skip the cast for this value",
																	keys[i], tableName )
														end
													end		
												end
												
											end
						
											offset += i
	
										//
										// Make the merge sql statements
										//
										
										if ( dbConnect.IsOracle() )
												
											stmt = Str.Format( "MERGE INTO %1 a " + \
																"USING ( SELECT :A1 DataID FROM DUAL ) b " + \
																"ON ( a.DataID = b.DataID ) " + \
																"WHEN MATCHED THEN " + \
																	"UPDATE SET %2 WHERE a.DataID = b.DataID " + \
																"WHEN NOT MATCHED THEN " + \
																	"INSERT ( %3 ) VALUES ( %4 )", \
																tableName, \
																updateValueStr, \
																keyStr, valueStr )
											valueList = { @valueList, @( RecArray.GetRecord( bulkRecord ) ) }
																
										elseif ( dbConnect.IsMSSQL() )
									
											stmt = Str.Format( "MERGE INTO %1 a " + \
															"USING ( SELECT :A1 DataID ) b " + \
															"ON ( a.DataID = b.DataID ) " + \
															"WHEN MATCHED THEN " + \
																"UPDATE SET %2 " + \
															"WHEN NOT MATCHED THEN " + \
																"INSERT ( %3 ) VALUES ( %4 );", \
															tableName, \
															updateValueStr, \
															keyStr, valueStr )
											valueList = { @valueList, @( RecArray.GetRecord( bulkRecord ) ) }
																					
										elseif ( dbConnect.IsHANA() )
										
											stmt = Str.Format( "MERGE INTO %1 a " + \
															"USING ( SELECT :A1 DataID FROM DUMMY ) b " + \
															"ON ( a.DataID = b.DataID ) " + \
															"WHEN MATCHED THEN " + \
																"UPDATE SET %2 " + \
															"WHEN NOT MATCHED THEN " + \
																"INSERT ( %3 ) VALUES ( %4 )", \
															tableName, \
															updateValueStr, \
															keyStr, valueStr )
											valueList = { @valueList, @( RecArray.GetRecord( bulkRecord ) ) }
											
										elseif ( isPostgres )
		
											stmt = Str.Format( "INSERT INTO %1 ( %3 ) VALUES ( %4 ) ON CONFLICT ( DataID ) DO UPDATE SET %2", 
													tableName, updateValueStr, keyStr, valueStr )
													
											valueList = { @( RecArray.GetRecord( bulkRecord ) ) }
		
										else
					
											EchoError( "Unknown database type for MERGE at ",\
													__FILE__, ":", __LINE__ )
											ok = FALSE
											errMsg = [LLIAPI_ERRMSG.CantDetermineConnectionType]
																								
										end
									
									end
									
									
									if ( ok )
	
										//
										// add the values for the insert clause 
										//
					
										// for creation performance enhancements (Bulk API)
										// only use dbConnect.Exec and not CAPI.Exec
										dbResult = dbConnect.Exec( stmt, valueList )
					
										if ( IsError( dbResult ) )
					
											ok = FALSE
											apiError = dbResult
											errMsg = [LLIAPI_ERRMSG.CouldNotMergeValuesIntoTable]
											break
										end
									end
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
					end
					
					// 
					// clean up the entry in the program session
					//
					prgCtx.SetSessionProperty( .fColumnBulkRecordName, undefined )
		
				else
				
					prgCtx.SetSessionProperty( .fColumnBulkRecordName, columnBulkRecord )
					
				end
			
			end
		
		
			rtnVal.ok = ok 
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError 
		
			return rtnVal
			
		end
	endscript
	
	override script _GetSQLDataTypeName
		
		/**
		 * Return the data type identifier for a given integer data type.
		 * At this time, String types will return %type_char_64% or %type_char_255%; Date types
		 * will return %type_date%' all others will return %type_int%'.
		 *
		 * For String types in SQL server, the collation will also be included.
		 *
		 * This is used when creating the column schema.
		 *
		 * @param {Object} prgCtx       Program session object
		 * @param {Integer} dataType    The SQL data type
		 * @param {Boolean} sortable    Indicates whether the column is sortable
		 *
		 * @return {String} 
		 */
		
		function String _GetSQLDataTypeName( \
			Object		prgCtx, \
			Frame		dataSource, \
			Boolean		sortable )
		
			string		_dataTypeName
			
			Integer		dataType = dataSource.GetDataType().fDataType
			Dynamic		dT = dataSource.GetDataType()
			
			switch( dataType )
				
				case StringType
				
					if( dT.fType in {680,710} )
						_dataTypeName = '%type_long_string%'
					else
						_dataTypeName = getDtNameString( prgCtx,	dataSource, sortable)
					end
				end
				
				case 616
					_dataTypeName = getDtNameString( prgCtx,	dataSource, sortable)
				end
				
				case 631
					_dataTypeName = '%type_long_string%'
				end
				
				case 650
					_dataTypeName = getDtNameString( prgCtx,	dataSource, sortable)
				end
				
				case 651
					_dataTypeName = '%type_long_string%'
				end
				
				case 660
					_dataTypeName = '%type_long_string%'
				end
				
				case 680
					_dataTypeName = '%type_long_string%'
				end
				
				case 690
					_dataTypeName = '%type_long_string%'
				end
				
				case 691
					_dataTypeName = '%type_long_string%'
				end
				
				case DateType
					_dataTypeName = '%type_date%'
				end
				
				case 630
					_dataTypeName = '%type_date%'
				end
				
				default
					_dataTypeName = '%type_int%'					
				end
			
			end
		
			return _dataTypeName
		end
		
		function	string getDtNameString( Object prgCtx, Frame	dataSource, Boolean	sortable)
				
			Integer	typeCharSize = .GetDataSourceTypeCharSize( dataSource )	
			String	dtName
			if( typeCharSize <= 512 )
				dtName = Str.Format( '%%type_char_%1%%', typeCharSize )
			else
				dtName = Str.Format( 'nvarchar(%1)', typeCharSize )
			end
			if ( prgCtx.fDBConnect.IsMSSQL() && sortable )

				dtName += Str.Format( ' COLLATE %1', LLIAPI::LanguagePkg.GetDatabaseCollation( prgCtx ) )

			end			
			return dtName
		end
	endscript	
	
	override script GetLocalColumns 
		/*
		* Get selected columns for this location and inherited columns from parents.
		* Only available columns are shown. If the user does not have See perm on the column
		* then local selected columns have the name set to "unauthorized" and "locked" is set to 1;
		* inherited columns without user perms are hidden. 
		*
		* @param {Object} prgCtx
		* @param {Integer} nodeId
		* @param {List} excludedColumns
		*
		* @return {Assoc}
		* @returnFeature {Boolean} ok
		* @returnFeature {String} errMsg
		* @returnFeature {Dynamic} apiError
		* @returnFeature {RecArray} selectedColumns
		*/
		function Assoc GetLocalColumns( \
			Object		prgCtx, \
			Integer		nodeId, \
			List		excludedColumns = {} )
		
			Assoc		rtnVal
			String		errMsg
			Dynamic		apiError
			Dynamic		checkVal
			RecArray	myColumns
			Record		rec
			Integer		columnId
			Assoc		columns
			Assoc		column
			Dynamic		columnNode
			Integer		locationID
			DAPINODE	locationNode
			Assoc		locationNodes
			Assoc		locationNodeIDs
			List		ancestors
			Assoc		ancestorAssoc
			String		name
			Integer		locked
			Integer		i
			String		languageCode
			
			Boolean		ok				= TRUE
			Assoc		selectedIds		= Assoc.CreateAssoc( FALSE )
			Object		dbConnect		= prgCtx.fDBConnect
			Boolean		isAvailable 	= FALSE
			Boolean		hasPermission 	= Undefined
			Integer		numHidden		= 1
			RecArray	selectedColumns = RecArray.Create( { "id", "name", "locked", "isDefaultColumn", "columnInfo", "hasPermission", "sortIndex"  } )
			RecArray	inheritedColumns= RecArray.Create( { "id", "name", "locked", "isDefaultColumn", "columnInfo", "hasPermission", "location", "sortIndex1", "sortIndex2", "isDisplayed" } )
			String		sqlStr = "select dcl.* from DColumnLocation dcl, DBrowseAncestors dba where dba.AncestorID=dcl.DataID and dba.DataID=:A1 UNION ALL select * from DColumnLocation where DataID=:A1"
			CAPILOGIN	login = prgCtx.fDbConnect.fLogin
			
			Object      columnLLNode
			Dynamic     columnAttrData
			Assoc       columnAttrs   
			Boolean		isInherited 
			
			//get local & inherited columns selected
		 	checkVal = CAPI.Exec( dbConnect.fConnection, sqlStr, nodeId, nodeId )
		 	
		 	if ( IsNotError( checkVal ) )
		 	
		 		myColumns = checkVal
		 	
		 	else
		 	
				ok = FALSE
				errMsg = [LLIAPI_ERRMSG.CouldNotRetrieveValuesFromTheColumnLocationTable]
				apiError = checkVal
		
		 	end	
			
			//get all column definitions	
			if ( ok && ( Length( myColumns ) > 0 ) )
				
				checkVal = .GetAllColumns( prgCtx )
				
				if ( checkVal.ok == TRUE )
				
					columns = checkVal.columns
				
				else
				
					ok = FALSE
					errMsg = checkVal.errMsg
					apiError = checkVal.apiError
				
				end
					
				// Get ordered ancestor list and store the depth of each ancestor in an Assoc for lookup and sorting later
				if ( ok )
					
					checkVal = $LLIAPI.BrowseAncestors.GetOrderedAncestorIDs( prgCtx, nodeId, TRUE )
					
					if ( checkVal.ok == TRUE )
					
						ancestors = checkVal.ancestorList
						
						for i = 1 to Length( ancestors )
						
							ancestorAssoc.( ancestors[ i ] ) = i
						end
						
						// Add an "ancestor" for the current location
						ancestorAssoc.( nodeID ) = Length( ancestors ) + 1
					
					else
					
						ok = FALSE
						errMsg = checkVal.errMsg
						apiError = checkVal.apiError
					
					end
						
				end	
		
		
				//
				// Get the users preferred metadata language.
				//
				if ( ok )
				
					checkVal = UAPI.GetUserLanguage( login )
					
					if ( IsNotError( languageCode ) )
					
						languageCode = checkVal
					
					else	
						ok = FALSE
						errMsg = [WEBNODE_ERRMSG.ErrorRetrievingUserDefaultLanguage]
						apiError = checkVal
					end
		              
				end
				
				if ( ok ) 
			
					checkVal = ._MarkColumnsDisplayable( myColumns, ancestorAssoc )
					
				 	if ( checkVal.ok == TRUE )
				
				 		myColumns = checkVal.myColumns
				 		
				 	else
				 	
						ok = FALSE
						errMsg = checkVal.errMsg
						apiError = checkVal.apiError
				 	end	
				end
						
				if ( ok )
				
					for rec in myColumns
					
						columnId = rec.ColumnID
						
						if ( !( columnId in excludedColumns ) )
						
							column = columns.( columnId )
							
							if ( IsDefined( column ) )
						
								// check Availability
								isAvailable = FALSE
								
								if ( column.availabilityGlobal )
								
									isAvailable = TRUE
								
								elseif ( ( column.availabilitySpecific ) && ( ( nodeId in column.locations ) || ( ._HasCommonListElement( column.locations, ancestors ) ) ) )
									
									isAvailable = TRUE
				
								end
											
								if ( isAvailable ) 
					
									//check Permission
									hasPermission = ._UserHasPermsForColumn( prgCtx, column )
									
									if ( hasPermission )
									
										name = column.names.( languageCode )
										locked = 0
										
									else
									
										name = Str.Format( [LLIAPI_LABEL.Unauthorized_1], numHidden )
										numHidden += 1
										locked = 1
				
									end
									
									//add to appropriate recArray
									if ( rec.DataID == nodeID && !( rec.DisplayOrder in { .fCOLUMN_DISPLAY, .fCOLUMN_HIDDEN } ) )
									
										RecArray.AddRecord( selectedColumns, { columnId, name, locked, column.isSystemColumn, column, hasPermission, rec.DisplayOrder } )
									
									else
										// get inheritted columns
										isInherited = TRUE
										
										// get column node and check for settings attributes 
										// <-- patched
										columnNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, columnID )
										if ( IsDefined( columnNode ) && IsNotError( columnNode ) )
											columnLLNode = $LLIAPI.LLNodeSubsystem.GetItem( columnNode.pSubType )
											if IsDefined( columnLLNode ) && IsNotError( columnLLNode )
												columnAttrData = columnLLNode.NodeCategoriesGet( columnNode )
												
												if ( columnAttrData.ok == TRUE )
													columnAttrs = PAWDATTRIBUTES::Utils::Utils.ParseCategory(columnAttrData.AttrData)
													
													if (isDefined( columnAttrs ) && IsFeature( columnAttrs, 'IsInherited' ) && IsDefined( columnAttrs.IsInherited ))
														if Type( columnAttrs.IsInherited ) == BOOLEANTYPE && columnAttrs.IsInherited == FALSE
															isInherited = FALSE
														end
													end
													
												end
												
											end
										end
										//  end patched -->
										
										if ( hasPermission && isInherited )
										
											if ( !Assoc.IsKey( locationNodeIDs, columnID ) )
											
												locationNodeIDs.( columnID ) = rec.DataID
											end
		
											locationID = locationNodeIDs.( columnID )
											
											if ( !Assoc.IsKey( locationNodes, locationID ) )
											
												locationNodes.( locationID ) = DAPI.GetNodeByID( prgCtx.DSession().fSession, locationID )
											end
				
											locationNode = locationNodes.( locationID )
											
											RecArray.AddRecord( inheritedColumns, { columnId, name, 0, column.isSystemColumn, column, hasPermission, locationNode, ancestorAssoc.( rec.DataId ), rec.DisplayOrder, rec.displayable } )
										end
									end
								end // IsDefined
							end //isAvailable
						end //not excluded
					end //for column
				end
			
				//
				//Sort and check for duplicates	
				//
				inheritedColumns = RecArray.Sort( inheritedColumns, { RecArray.IsColumn( inheritedColumns, 'sortIndex1' ) * -1, 'sortIndex2' } )
				
				for i = Length( inheritedColumns ) downto 1
				
					if ( selectedIds.( inheritedColumns[ i ].id ) == TRUE )
					
						RecArray.DropRecord( inheritedColumns, i )
			
					else
					
						selectedIds.( inheritedColumns[ i ].id ) = TRUE
						
					end
				
				end
			
				inheritedColumns = RecArray.Sort( inheritedColumns, { "sortIndex1", "sortIndex2" } )
				RecArray.DropField( inheritedColumns, "sortIndex1" )
				RecArray.DropField( inheritedColumns, "sortIndex2" )
			
				
				for i = Length( selectedColumns ) downto 1
				
					if ( selectedIDs.( selectedColumns[ i ].id ) == TRUE )
					
						RecArray.DropRecord( selectedColumns, i )
					
					else
					
						selectedIds.( selectedColumns[ i ].id ) = TRUE
					end
				
				end
			
				selectedColumns = RecArray.Sort( selectedColumns, "sortIndex" )
				RecArray.DropField( selectedColumns, "sortIndex" )
			end
		
			rtnVal.OK = ok
			rtnVal.ApiError = apiError
			rtnVal.ErrMsg = errMsg
			rtnVal.selectedColumns = selectedColumns
			rtnVal.inheritedColumns = inheritedColumns
			
			return rtnVal
		end
	endscript
	
	override script SetColumnValue 
		/**
		* Adds or inserts a column value to a column associated with a given data source ID.
		* This utility will perform the necessary conversion of data to insert
		* into the database.
		*
		* @param {Object} prgCtx
		* @param {String} dataSourceID
		* @param {Integer} objectID
		* @param {Dynamic} value
		*
		* @return {Assoc}
		* @returnFeature {Boolean} ok
		* @returnFeature {String} errMsg
		* @returnFeature {Dynamic} apiError
		*/
		function Assoc SetColumnValue( \
			Object		prgCtx, \
			String		dataSourceID, \
			Integer		objectID, \
			Dynamic		value )
			
			Assoc		rtnVal
			String		errMsg
			Dynamic		apiError
			Dynamic		checkVal
			
			Boolean		ok			= TRUE	
			
			Assoc       newValue
			
			checkVal = .SetColumnValueList( prgCtx, dataSourceID, objectID, { value } )
			
			if ( checkVal.ok == FALSE )
			
				ok = FALSE
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError
			
			end
			
			// <-- patched
			// if xref is updated then update xReferenceColumn
			if ok && dataSourceID == "recman_xref"
				newValue = PAWDATTRIBUTES::Utils::Utils.XRefsForFacetAndColumn( prgCtx, objectID)
				
				if newValue.ok
					checkVal = .SetColumnValueList( prgCtx, "sys_XReference", objectID, { newValue.allXRefStr } )
				
					if ( checkVal.ok == FALSE )
					
						ok = FALSE
						errMsg = checkVal.errMsg
						apiError = checkVal.apiError
					
					end
				end
			end
			// end patched -->
			
			rtnVal.ok = ok
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
			
			return rtnVal
		end
	endscript
	
	override script DeleteColumnValue 
		/**
		* Removes a value from a column.
		*
		* @param {Object} prgCtx
		* @param {String} dataSourceID
		* @param {Integer} objectID
		*
		* @return {Assoc}
		* @returnFeature {Boolean} ok
		* @returnFeature {String} errMsg
		* @returnFeature {Dynamic} apiError
		*/
		function Assoc DeleteColumnValue( \
			Object		prgCtx, \
			String		dataSourceID, \
			Integer		objectID )
			
			Assoc		rtnVal
			String		errMsg
			Dynamic		apiError
			Dynamic		checkVal
			Dynamic		columnBulkRecord
			Assoc		columnData
			String		tableName
			String		columnName
			String		stmt
			Boolean		sortable
			Record		bulkRecord
		
			Boolean		ok			= TRUE	
			Object		dbConnect	= prgCtx.fDBConnect
			
			Assoc       newValue
		
			// Load the column data assoc from the data source ID
			
			checkVal = .GetColumnFromDataSourceID( prgCtx, dataSourceID )
		
			if ( checkVal.OK == TRUE )
				
				columnData = checkVal.ColumnData
				
			else
			
				ok = FALSE
				errMsg = checkVal.ErrMsg
				apiError = checkVal.ApiError
				
			end
			
			// Get the information required to build the INSERT/UPDATE statements below
			// This includes whether or not the column is sortable, which impacts the table selection;
			// as well as the column to select from that table.
			
			if ( ok && IsDefined( columnData ) )
		
				if ( Assoc.IsKey( columnData, 'sortable' ) && \
					Assoc.IsKey( columnData, 'columnName' ) )
				
					columnName = columnData.ColumnName
					sortable = columnData.Sortable
		
				else
					
					ok = FALSE
					errMsg = [LLIAPI_ERRMSG.CouldNotGetColumnData]
							
				end
		
			end
				
			// Delete the column value by setting it to NULL.
			
			if ( ok && IsDefined( columnData ) && IsDefined( columnName ) )
		
				if ( sortable )
							
					tableName = .fFilterTableName
		
				else
				
					tableName = .fDisplayTableName
					
				end
				
				//
				// look for setting in the program session
				//
				columnBulkRecord = prgCtx.GetSessionProperty( .fColumnBulkRecordName )
			
				if ( IsDefined( columnBulkRecord ) && ( columnBulkRecord.objectID == objectID ) ) 
				
					//
					// The local structure is defined to simply record the values
					// update the field and it will be set to the system later
					// See StartBulkAdd
					// 
					columnBulkRecord.HasData.( tableName ) = TRUE
					columnBulkRecord.HasData.( columnName ) = TRUE
					
					bulkRecord = columnBulkRecord.( tableName )
					bulkRecord.( columnName ) = Undefined
					prgCtx.SetSessionProperty( .fColumnBulkRecordName, columnBulkRecord )
					
				else		
				
					if ( dbConnect.StartTrans() )
					
						stmt = Str.Format( "UPDATE %1 SET %2 = NULL WHERE DataID = :A1", tableName, columnName )
												
						checkVal = CAPI.Exec( dbConnect.fConnection, stmt, objectID )
						
						if ( IsError( checkVal ) )
							
							ok = FALSE
							errMsg = [LLIAPI_ERRMSG.CouldNotUpdateTheColumnTable]
							apiError = checkVal
							
						end
						
					
						if ( dbConnect.EndTrans( ok ) != TRUE )
					
							ok = FALSE
							errMsg = [LLIAPI_ERRMSG.UnableToEndTransaction]
						
						end
				
					else
					
						ok = FALSE
						errMsg = [LLIAPI_ERRMSG.UnableToStartTransaction_]
						
					end
				end
			end
			
			// <-- patched
			// if xref is updated then update xReferenceColumn
			if ok && dataSourceID == "recman_xref"
				newValue = PAWDATTRIBUTES::Utils::Utils.XRefsForFacetAndColumn( prgCtx, objectID)
				
				if newValue.ok
					checkVal = .SetColumnValueList( prgCtx, "sys_XReference", objectID, { newValue.allXRefStr } )
				
					if ( checkVal.ok == FALSE )
					
						ok = FALSE
						errMsg = checkVal.errMsg
						apiError = checkVal.apiError
					
					end
				end
			end
			// end patched -->
			
			rtnVal.ok = ok
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
			
			return rtnVal
		end
	endscript
	
	override script SetColumnValueList 
		/**
		 * Adds or inserts a list of column values to a column associated with a given data source ID.
		 * This utility will perform the necessary conversion of data to insert into the database.
		 *
		 * NOTE: Lists of string values will be concatenated; for all other types, only the first value
		 * from the list will be added to the database.
		 *
		 * @param {Object} prgCtx 
		 * @param {String} dataSourceID 
		 * @param {Integer} objectID 
		 * @param {List} values 
		 *
		 * @return {Assoc} 
		 * @returnFeature {Boolean} ok 
		 * @returnFeature {String} errMsg 
		 * @returnFeature {Dynamic} apiError 
		 * @returnFeature {Boolean} valueChanged    Whether the value actually changed
		 */
		function Assoc SetColumnValueList(
			Object		prgCtx,
			String		dataSourceID,
			Integer		objectID,
			List		values )
				
		
			Assoc		checkVal
			Assoc		columnData
			Assoc		rtnVal
			Boolean		sortable
			Dynamic		apiError
		
			Dynamic		columnBulkRecord
			Dynamic 	dbResult
			Dynamic		value
			Frame		dataSource
			Integer		i
			Object		dataType
			Record		bulkRecord
			String		columnName
			String		errMsg
			String 		setColumnKey
			String		stmt
			String		tableName
		
				
			Boolean		ok					= TRUE
			Boolean		columnValueChanged 	= FALSE
			Object		dbConnect			= prgCtx.fDBConnect
				
				
			// Load the column data assoc from the data source ID
				
			checkVal = .GetColumnFromDataSourceID( prgCtx, dataSourceID )
			
			if ( checkVal.ok == TRUE )
					
				columnData = checkVal.columnData
					
			else
				
				ok = FALSE
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError
			end
			
			// Get a data source object in order to convert the value
			if ( ok && IsDefined( columnData ) )
					
				checkVal = .GetDataSource( prgCtx, dataSourceID )
					
				if ( checkVal.ok == TRUE )
					
					dataSource = checkVal.dataSource
						
					if ( IsDefined( dataSource ) )
						
						dataType = dataSource.GetDataType()
							
						//
						// If it's a string type, then we can concatenate multiple values together, 
						// converting each value to the database value and removing any empty values.
						// Otherwise we just get to put one value into the database.
						//
						if ( ( dataType.fDataType == StringType ) && ( Length( values ) > 1 ) )
		
							for i = Length( values ) downto 1
								
								values[ i ] = dataType.ConvertDataSourceValueToDBValue( values[ i ], dataSource )
									
								if ( IsUndefined( values[ i ] ) || Length( values[ i ] ) == 0 )
									
									// remove the empty value
									values = values[ : i - 1 ] + values[ i + 1 : ]
								end
							end
								
							value = Str.Catenate( values, '; ' )[ : -3 ]
								
						else
							
							value = values[ 1 ]
							
						end
							
		                                if( dataType.fType == 600 ) 
							value = dataType.ConvertDataSourceValueToDBValue( value, dataSource, objectID )	
						elseif( dataType.fType == 670 )
							value = ( value )?1:0
						else
							value = dataType.ConvertDataSourceValueToDBValue( value, dataSource )					
						end
					end
					
		
		
				else
					
					ok = FALSE
					errMsg = checkVal.errMsg
					apiError = checkVal.apiError
				end
			end
				
			// Get the information required to build the INSERT/UPDATE statements below
			// This includes whether or not the column is sortable, which impacts the table selection;
			// as well as the column to select from that table.
				
			if ( ok && IsDefined( columnData ) )
			
				if ( Assoc.IsKey( columnData, 'sortable' ) && Assoc.IsKey( columnData, 'columnName' ) )
					
					sortable = columnData.Sortable
					columnName = columnData.ColumnName
					
					if ( sortable )
									
						tableName = .fFilterTableName
				
					else
						
						tableName = .fDisplayTableName
					end
						
				else
						
					ok = FALSE
					errMsg = [LLIAPI_ERRMSG.CouldNotGetColumnData]
				end
			end
				
			// Check to see if a row already exists in the column table for this object; if it does, then
			// do an update, otherwise do an insert.
				
			if ( ok && IsDefined( columnData ) && IsDefined( columnName ) )
				
				//
				// look for setting in the program session
				//
				columnBulkRecord = prgCtx.GetSessionProperty( .fColumnBulkRecordName )
				
				if ( IsDefined( columnBulkRecord ) && ( columnBulkRecord.objectID == objectID ) ) 
					
					//
					// The local structure is defined to simply record the values
					// update the field and it will be set to the system later
					// See StartBulkAdd
					// 
		
		
		
					bulkRecord = columnBulkRecord.( tableName )
		
					// only mark the column for update if the value has changed
					if ( ( IsFeature( bulkRecord, columnName ) ) && ( bulkRecord.( columnName ) != value ) )
		
						bulkRecord.( columnName ) = value
						columnBulkRecord.HasData.( tableName ) = TRUE
						columnBulkRecord.HasData.( columnName ) = TRUE
						columnValueChanged = TRUE 
							
					end
		
					prgCtx.SetSessionProperty( .fColumnBulkRecordName, columnBulkRecord )
						
				else
			
		
					// Only update the field if it has changed.  This saves on unneeded updates to the db 
		
					setColumnKey = Str.Format( "SetColumnValueList_%1_%2_%3", columnName, value, objectID )				
					columnValueChanged = prgCtx.GetSessionProperty( setColumnKey )
		
					if ( IsUndefined( columnValueChanged ) || columnValueChanged )
		
						// Check to see if the value is already there.
		
		                                // <-- patched
						if ( Type( value ) == StringType )
							stmt = Str.Format( 'SELECT 1 FROM %1 WHERE %2 = %3 AND DataID = %4', tableName, columnName, Str.SQLString(value), objectID )
								
							dbResult = CAPI.Exec( dbConnect.fConnection, stmt )
						else
							stmt = Str.Format( 'SELECT 1 FROM %1 WHERE %2 = :A1 AND DataID = :A2', tableName, columnName )
								
							dbResult = CAPI.Exec( dbConnect.fConnection, stmt, value, objectID )
						end
								
						// end patched -->
											
		
		
						if ( IsNotError( dbResult ) )
							
							if ( Length( dbResult ) > 0 ) 
								
								// If this returns one record, then the value is correct and nothing needs to be done
								columnValueChanged = FALSE
							else
		
								columnValueChanged = TRUE
							end
								
						else
				
							ok = FALSE
							apiError = dbResult
							errMsg = Str.Format( [LLIAPI_ERRMSG.CouldNotSetTheValue1For2], value, columnName )
						end
					end
			
					if ( ok && columnValueChanged )
						
						if ( dbConnect.StartTrans() )
		
							// Attempt to do an UPDATE.  If it succeeds, and a row is updated, then we are done;
							// otherwise, if it succeeds but no row is updated, try an INSERT. 
							stmt = Str.Format( 'UPDATE %1 SET %2 = :A1 WHERE DataID = :A2', tableName, columnName )
								
							dbResult = CAPI.Exec( dbConnect.fConnection, stmt, value, objectID )
								
							if ( IsNotError( dbResult ) )
								
								// CAPI.Exec returns a count of the number of records updated.  If it is zero, then try an INSERT.
								if ( dbResult == 0 )
									
									stmt = Str.Format( 'INSERT INTO %1 ( DataID, %2 ) VALUES ( :A1, :A2 )', tableName, columnName )
										
									dbResult = CAPI.Exec( dbConnect.fConnection, stmt, objectID, value )
										
									if ( IsNotError( dbResult ) )
										
										prgCtx.SetSessionProperty( setColumnKey, TRUE )
		
									else
										
										ok = FALSE
										apiError = dbResult
										errMsg = Str.Format( [LLIAPI_ERRMSG.CouldNotSetTheValue1For2], value, columnName )
									end
								else
		
									prgCtx.SetSessionProperty( setColumnKey, TRUE )
											
								end
								
							else
									
								ok = FALSE
								apiError = dbResult
								errMsg = Str.Format( [LLIAPI_ERRMSG.CouldNotSetTheValue1For2], value, columnName )
							end
		
							if ( dbConnect.EndTrans( ok ) != TRUE )
							
								ok = FALSE
								errMsg = [LLIAPI_ERRMSG.UnableToEndTransaction]
							end
		
						else
							
							ok = FALSE
							errMsg = [LLIAPI_ERRMSG.UnableToStartTransaction_]
						end
					end
				end	
			end
					
			rtnVal.ok = ok
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
			rtnVal.valueChanged = columnValueChanged
		
			return rtnVal
		end
	endscript
	
	/*
	public function New()
	
		Dynamic _new = OS.NewTemp( this )
		.WrapScript( .objectAttrData, 'GetDataSourceTypeCharSize', .GetDataSourceTypeCharSize )
		.WrapScript( .objectAttrData, '_GetSQLDataTypeName', ._GetSQLDataTypeName )
		.WrapScript( .objectAttrData, 'GetLocalColumns', .GetLocalColumns )
		.WrapScript( .objectAttrData, 'SetColumnValue', .SetColumnValue )
		.WrapScript( .objectAttrData, 'DeleteColumnValue', .DeleteColumnValue )
		.WrapScript( .objectAttrData, 'SetColumnValueList', .SetColumnValueList )
		return _new
	end
	 */
end
