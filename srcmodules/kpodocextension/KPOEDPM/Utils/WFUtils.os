package KPOEDPM::Utils

public Object WFUtils inherits KPOEDPM::KPOEDPMRoot
	
	function Assoc getWFSettings( Object prgCtx )
		
		Assoc		rtnVal = Assoc{"ok": true, "errMsg": ""}
		
		//TEM add getting from settings
		//const
		Assoc		settings = Assoc{
				"mainWFID": 10813418, //10758986, 10807449,
				"subWFID": Assoc{"A":10758987, "R":10758988, "I":10806860},
				"DCCGroupID": 3811592,
				"PEDAdminGroupID": 3981822,
				"NotifTemplateStart": Assoc{"A":"EDPM_WF_Approve", "R":"EDPM_WF_Review", "I":"EDPM_WF_Info"}
				
		}
		
		rtnVal.settings = settings
		
		return rtnVal
		
	end
	
	function void _testStartWF()
		
		Integer		transmittalID = 10814346
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()		
		Assoc		res
		
		res = .startMainWF( prgCtx, transmittalID )
		
		echo('test')
	end
	
	function void _testSetTransDocuments()
		Integer		transmittalID = 10814346
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()		
		Assoc		res
		
		res = .setTransmittalDocuments( prgCtx, transmittalID, 0 )
		
		echo('test')
	end
	
	function void _testAnything()
		
		String		sqlStr = "insert into %1 (%2) values %3"
		List		values = {
	 			"MainWFID, Action, UserID",
				{ 123, 'Main WF Started', 123}
			}
				
		sqlStr = Str.Format(sqlStr, "KPO_EDPM_WF_Audit", values[1], Str.SQLString(values[2]))
		echo(sqlStr)
		
	end
	
	function void _testParseDDM()
		
		Integer		transmittalID = 10814346
		Integer		idDDM = 10813599
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()		
		Assoc		res, transInfo, dataTasks
		
		res = .parseDDM( prgCtx, idDDM )
		
		dataTasks = res.dataTasks

		res = .getTransmittalInfo( prgCtx, transmittalID )
		
		transInfo = res.data

		res = .sendSubWF( prgCtx, dataTasks, transInfo, 0 )
		
		//fill info in table
		
		echo('test ddm')
		
	end
	
	function Assoc sendSubWF( Object prgCtx, Assoc dataTasks, Assoc transInfo, Integer mainWorkID )
		
		Assoc		rtnVal = Assoc{"ok": true, "errMsg": ""}
		Assoc		settings, discipline
		Dynamic		role, disc, doc, res, key
		Assoc		tasks = Assoc.CreateAssoc()
		String		docName
		Object		dapiCtx	= prgCtx.DSession()
		DAPINODE	mapDapi
		DAPINODE	transNode
		Object		tmpData, attrObj
		Record		mapInfo, p
		String		wfName
		Integer		userID, workID
		List		values
		Integer		projectID
		
		transNode = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, transInfo.transData.trans_id )
		//get settings
		res = .getWFSettings(prgCtx)
		if res.ok
			settings = res.settings
		else
			//TEM add return
		end
		
		//preparing tasks list
		for doc in transInfo.documentsFormData.documentsData.Documents
			docName = doc.Name
			if isFeature(dataTasks, docName)
				for role in Assoc.Keys(dataTasks.(docName))
					
					for disc in dataTasks.(docName).(role)
						
						if isFeature(tasks, {disc, role})
							tasks.({disc, role}) = List.SetAdd(tasks.({disc, role}),doc)
						else
							tasks.({disc, role}) = {doc}
						end
						
						
					end
				end
			else
				return Assoc{"ok": false, "errMsg": "There is no document in DDM"} //fix
			end
		end
		
		//starting subWFs
		projectID = transInfo.transHeaderData.ProjectID
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction( con )
		
		for key in Assoc.Keys(tasks)
			
			//get discipline info
			res = $KPOTransmittalExtension.TransUpdateUtils.CheckDiscipline(
								prgCtx,
								key[1],
								projectID )
			if res.ok
				discipline = res.discipline
			end //add error checking
			
			//get role map
			if !(isFeature(settings.subWFID, key[2]))
				
			end// add error checking
			
			//start wf
			mapDapi = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, settings.subWFID.(key[2]) )
			tmpData = $WFMain.WFMapPkg.SetMapTempStorage( \
					prgCtx, \
					mapDapi, \
					0, \
					Undefined, \
					Undefined, \
					True )
			mapInfo = tmpData.mapInfo
			
			wfName = transNode.pName 
			mapInfo.mapInfo.TITLE = Str.Format("%1 (%2 - %3 - DDM)", wfName, key[1], key[2])
			
			//set performers
			attrObj = $WFMain.WFPackageSubsystem.GetItemByName( 'WFAttributes' )
			
			for p in mapInfo.WORK_PACKAGES
	
				if ( { p.Type, p.SubType } == { attrObj.fType, attrObj.fSubType } )
	
					if( isUndefined( p.USERDATA ) )
	
						rtnVal.OK = FALSE
						rtnVal.ErrMsg = "WF Initiation error."
						CAPI.EndTransaction( con, CAPI.rollback )
						return rtnVal
	
					end
	
					Assoc		attrPkg = p.USERDATA.Content.RootSet
					Assoc		attrData = attrPkg.ValueTemplate.Values[1]
					Assoc		attr
	
	
					for attr in attrPkg.Children
	
						if ( IsFeature( attr, "DisplayName" ) && IsDefined( attr.DisplayName ) )
	
							if ( attr.DisplayName == "Performers" )
	
								attrData.( attr.ID ).Values = discipline.users //fix
	
							end
	
						end
	
					end
	
					p.USERDATA.Content.RootSet.ValueTemplate.Values[1] = attrData
	
				end
	
			end
			
			if rtnVal.ok
				res = $WebWork.WFPkg.StartWorkflow( prgCtx, mapInfo, settings.MainWFID)
				if IsError(res) || !(res.ok)
					rtnVal.ok = false
					rtnVal.ErrMsg = "Error starting WF"
				end//error fix - rollback
			end
			
			workID = res.WorkID
			
			values = {
		 			"MainWFID, SubWFID, Discipline_ID, Discipline_Name, Role_ID, Role_Name, StartDate, Iteration, Status",
					{ mainWorkID, workID, discipline.Attr_RecordID, key[1], 0, key[2], Date.DateToString(Date.Now(), '%Y-%m-%d %H:%M:%S' ), 0, 'Assigned'}
				}
				
			$KPOEDPM.WFUtils.insertWFTableRecord(prgCtx,"KPO_EDPM_WF_SubWF", values)
			
			//set subwf audit
			for userID in discipline.users
				
				values = {
		 			"UserID, SubWFID, StartDate, Status",
					{ userID, workID, Date.DateToString(Date.Now(), '%Y-%m-%d %H:%M:%S' ), 'Assigned'}
				}
				
				$KPOEDPM.WFUtils.insertWFTableRecord(prgCtx,"KPO_EDPM_WF_SubWF_Performers", values)
				
			end
			
			for doc in tasks.(key)
				values = {
		 			"SubWFID, Compound_ID, Release_ID, Status",
					{ workID, doc.DataID, doc.VersionNum, 'Active'}
				}
				
				$KPOEDPM.WFUtils.insertWFTableRecord(prgCtx,"KPO_EDPM_WF_SubWF_Documents", values)
			end
			
		end
		
		CAPI.EndTransaction( con, CAPI.COMMIT )		
		
		return rtnVal
		
	end
	
	function Assoc parseDDM( Object prgCtx, Integer idDDM )
		
		Assoc		rtnVal = Assoc{"ok": true, "errMsg": ""}
		Assoc		settings, dataTasks = Assoc.CreateAssoc()
		Integer		idxDoc, idxDiscipFirst, idxHeaderRow, row, n, m
		DAPINODE	nodeDDM
		DAPIVERSION	versDDM
		Dynamic		status, DDMn, docName, discName, discColumn
		Object		fileReader
		String		uuid, fmpath
		List		l, DDM, discList, disc, dataInfo = {}
		List		taskRoles = {"A", "R"}
		String		infoRole = "I"
		
		//get matrix by DDM file
		status = CAPI.IniGet( prgCtx.fDBConnect.fLogin, 'KPOTransmittalExtension', 'GeneralSettings' )

		if ( isError( status ) || isUnDefined( status ) )

			return Undefined

		end
		
		settings = status
		
		idxDoc = settings.DDMDocColumn
		idxDiscipFirst = settings.DDMDisciplineFirstColumn
		idxHeaderRow = settings.DDMDisciplineRow
		
		nodeDDM = DAPI.GetNodeByID( prgCtx.DapiSess(), idDDM )
		
		if isError( nodeDDM )

			status = prgCtx.DSession().checkError( nodeDDM )

			return Undefined

			//TODO .fError

		end
		
		versDDM = DAPI.GetVersion( nodeDDM, DAPI.VERSION_GET_CURRENT )

		if isError( versDDM )

			status = prgCtx.DSession().checkError( versDDM )

			return Undefined

			//TODO .fError

		end
		
		uuid = KPOEXCELUTILS::Root::Utils.newUUID()
		fmpath = $KERNEL.SystemPreferences.GetPrefGeneral( "OTHOME", ".\\" ) + "\\temp\\" + uuid
		status = DAPI.FetchVersion( versDDM, fmpath )

		if isError( status )

			status = prgCtx.DSession().checkError( versDDM )

			return Undefined

			//TODO .fError

		end

		//read excel
		fileReader = OS.NewTemp( KPOEXCELUTILS::CoreExcel::ExcelTableFileReader )
		status = fileReader.openFile( fmpath )

		if !status.ok

			OS.Delete( fileReader )
			File.Delete( File.StringToFile( fmpath ) )

			return Undefined

			//TODO .fError

		end

		status = fileReader.readNextRow()

		if !status.ok

			return Undefined

			//TODO .fError

		end

		if isUndefined( status.row )

			fileReader.closeFile()
			OS.Delete( fileReader )
			File.Delete( File.StringToFile( fmpath ) )

			return Undefined

			//TODO .fError

		end

		//read column names
		l = status.row
		DDM = List.SetAdd( DDM, l )

		//read columns data
		status = fileReader.readNextRow()

		if !status.ok

			fileReader.closeFile()
			OS.Delete( fileReader )
			File.Delete( File.StringToFile( fmpath ) )

			return Undefined

			//TODO .fError

		end

		while isDefined( status.row )

			l = status.row
			l = List.SetAdd( l, row )
			DDM = List.SetAdd( DDM, l )

			row += 1
			status = fileReader.readNextRow()

			if !status.ok

				fileReader.closeFile()
				OS.Delete( fileReader )

				break

			end

		end //end of column reading

		if( !status.ok )

			return Undefined

			//TODO .fError

		end

		fileReader.closeFile()
		OS.Delete( fileReader )
		File.Delete( File.StringToFile( fmpath ) )
		
		n = idxDiscipFirst
		m = idxHeaderRow
		
		DDMn = DDM[m]
		
		while n <= Length( DDMn )

			if !( isDefined( DDMn[n] )) || Type(DDMn[n])!= -1
				break
			end

			discList = List.SetAdd( discList, { DDMn[n], n } )
			n += 1

		end

		m += 1
		
		while ( m <= Length( DDM ) )
			
			DDMn = DDM[m]
			docName = DDMn[idxDoc]
			
			dataTasks.(docName) = Assoc.CreateAssoc() //check if doc exists in assoc?
			
			for disc in discList

				discName = disc[1]
				discColumn = disc[2]
				
				if ( isDefined( DDMn[discColumn] ) )
					
					if DDMn[discColumn] in taskRoles
						
						
						if !( isFeature( dataTasks.(docName), DDMn[discColumn] ) )
							dataTasks.(docName).(DDMn[discColumn]) = {discName}
						else
							dataTasks.(docName).(DDMn[discColumn]) = List.SetAdd(dataTasks.(docName).(DDMn[discColumn]),discName)
						end
						
					else
						//undefined role?
						if DDMn[discColumn] == infoRole
							dataInfo = List.SetAdd(dataInfo,discName)
						end
					end
					
				end
				
				
			end
			
			m += 1
			
		end
		
		rtnVal.dataTasks = dataTasks
		rtnVal.dataInfo = dataInfo
		
		return rtnVal
		
	end
	
	function Assoc getTransmittalInfo( Object prgCtx, Integer transmittalID )
		
		Assoc		rtnVal = Assoc{"ok": true, "errMsg": ""}
		DAPINODE	node
		Object		llnode
		Dynamic		status
		
		node = DAPI.GetNodeByID( prgCtx.DapiSess(), transmittalID )
		llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
		rtnVal.data = Assoc.CreateAssoc()
		
		status = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType ).GetTransmittalList( node ) //TODO .fError
		rtnVal.data.transList = status.TransmittalList
		
		status = $LLIAPI.LLNodeSubsystem.GetItem( rtnVal.data.transList.pSubType ).GetMetadata( rtnVal.data.transList )
		rtnVal.data.transListData = status.Metadata
		
		status = llnode.GetMetadata( node )
		rtnVal.data.transData = status.Metadata
		
		status = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType ).GetDocuments( node )
		rtnVal.data.documentsFormData = $TRANSMITTAL.TransmittalManager.GetDocumentsFormData(prgCtx, rtnVal.data.transData, rtnVal.data.transListData)
		
		status = $KPOTransmittalExtension.TransUpdateUtils.GetTransmittalHeaderData( prgCtx, transmittalID )
		rtnVal.data.transHeaderData = status.transHeaderData
		
		if !( status.ok )
			//error
		end
		
		return rtnVal
		
	end
	
	function Assoc getNodeCategoryAttrs( object PrgCtx, DAPINODE node )
		
		Object		llNode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
		Assoc		data = llnode.NodeCategoriesGet(node)
		Assoc		retVal, attrAliases, attrData, dictDisplayValue
		String		attrName, aliasName
		Dynamic		keyCat, attrID, attrRec, attrDef, dictKey
		List		dictKeysList
		
		if !data.OK
			retVal.ok = false
			retVal.errMsg = "Can't get category for the node"
			return retVal
		end
		
		for keyCat in Assoc.Keys(data.AttrData.fData)
			
			attrDef = data.AttrData.fDefinitions.(keyCat).Children
			attrData = data.AttrData.fData.(keyCat).Values[1]
			
			for attrRec in attrDef
				
				attrName = attrRec.DisplayName
				
				switch attrRec.Type
					
					case 600
						
						if isDefined( attrData.(attrRec.ID).Values[1] )
							
							dictDisplayValue = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDisplayValue(
												prgCtx, 
												attrRec.DictionaryID, 
												attrRec.DictionaryTableName, 
												attrRec.CurrentPrimaryKey, 
												attrData.(attrRec.ID).Values[1]
											)
							
							if dictDisplayValue.ok
								attrAliases.( attrName ) = IsDefined(dictDisplayValue.value) ? dictDisplayValue.value : "" //dictDisplayValue.value
							end
							
						else
							//getDictionaryAttributesList
							attrAliases.(attrName) = ""
							
						end
						
					end
					
					case 691, 650, 616, 651
						
						attrAliases.(attrName) = IsDefined(attrData.(attrRec.ID).Values[1]) ? attrData.(attrRec.ID).Values[1] : ""
					end
					
					case 630
						
						attrAliases.(attrName) = IsDefined(attrData.(attrRec.ID).Values[1]) ? Date.DateToString( attrData.(attrRec.ID).Values[1], "%d/%m/%Y" ) : ""
					end
					
					default
						
						attrAliases.(attrName) = IsDefined(attrData.(attrRec.ID).Values[1]) ? Str.ValueToString( attrData.(attrRec.ID).Values[1] ) : ""
					end
					
				end
				
			end
			
		end
		
		retVal.ok = true
		retVal.attrAliases = attrAliases
		
		return retVal
		
	end
	
	
	function Assoc setTransmittalDocuments( Object prgCtx, Integer transmittalID, Integer wfID )
		
		Assoc		rtnVal = Assoc{"ok": true, "errMsg": ""}
		Dynamic		status, rec
		Assoc		attrValues

		
		status = .getTransmittalInfo(prgCtx, transmittalID)
		
		for rec in status.data.documentsFormData.documentsData.Documents
			
			//get category data
			DAPINODE node = DAPI.GetNodeByID( prgCtx.DapiSess(), rec.DataID )
			attrValues = .getNodeCategoryAttrs(prgCtx, node)
			
			List		values = {
	 			"WFMainID, Compound_ID, Release_ID, DocTitleEng, DocTitleRu, DocKPONumber, DocSupNumber, Revision",
				{ wfID, rec.DataID, rec.VersionNum, attrValues.attrAliases.("Title (English)"), \
				attrValues.attrAliases.("Title (Russian)"), attrValues.attrAliases.("Complete Number"), \
				attrValues.attrAliases.("Supplier Document Number"), rec.DisplayVersion }
			}

	 		$KPOEDPM.WFUtils.insertWFTableRecord(prgCtx,"KPO_EDPM_WF_DocList", values)
			
		end
		
		return rtnVal
		
	end
	
	function Assoc insertWFTableRecord( Object prgCtx, String tableName, List values )
		
		Assoc		rtnVal = Assoc{"ok": true, "errMsg": ""}
		Dynamic		sqlRes
		String		sqlStr = "insert into %1 (%2) values %3"
		
		sqlStr = Str.Format(sqlStr, tableName, values[1], Str.SQLString(values[2]))
		sqlRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		
		if !(sqlRes.ok)
			.LOG(Str.Format("Put to audit error: %1", sqlRes.errMsg), "EDPM_WF_Errors.log")
		end
		
		return rtnVal
		
	end
	
	function Assoc updateNotifAuditRecord( Object prgCtx )
		
		Assoc		rtnVal = Assoc{"ok": true, "errMsg": ""}
		String		sqlStr
		Dynamic		sqlRes
		
		//.LOG("", "EDPM_WF_Errors_Log")
		
		return rtnVal
		
	end
	
	function Assoc startMainWF( Object prgCtx, Integer transmittalID )
		
		Assoc		rtnVal = Assoc{"ok": true, "errMsg": ""}
		Assoc		settings
		Dynamic		res, status
		Object		dapiCtx	= prgCtx.DSession()
		DAPINODE	mapDapi
		DAPINODE	transNode = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, transmittalID )
		Object		tmpData, attrObj
		Record		mapInfo, p
		String		wfName
		
		//get settings
		res = .getWFSettings(prgCtx)
		if res.ok
			settings = res.settings
		else
			//TEM add return
		end
		
		//get params from trans
		status = $KPOTransmittalExtension.TransUpdateUtils.GetTransmittalHeaderData( prgCtx, transmittalID )

		//map preparing
		mapDapi = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, settings.MainWFID )
		tmpData = $WFMain.WFMapPkg.SetMapTempStorage( \
					prgCtx, \
					mapDapi, \
					0, \
					Undefined, \
					Undefined, \
					True )
		mapInfo = tmpData.mapInfo
		
		//fill attributes	
		wfName = transNode.pName 
		mapInfo.mapInfo.TITLE = wfName
		
		attrObj = $WFMain.WFPackageSubsystem.GetItemByName( 'WFAttributes' )
		
		for p in mapInfo.WORK_PACKAGES

			if ( { p.Type, p.SubType } == { attrObj.fType, attrObj.fSubType } )

				if( isUndefined( p.USERDATA ) )

					rtnVal.OK = FALSE
					rtnVal.ErrMsg = "WF Initiation error."

					break

				end

				Assoc		attrPkg = p.USERDATA.Content.RootSet
				Assoc		attrData = attrPkg.ValueTemplate.Values[1]
				Assoc		attr
				Dynamic		rec
				Integer		recval


				for attr in attrPkg.Children

					if ( IsFeature( attr, "DisplayName" ) && IsDefined( attr.DisplayName ) )

						if ( attr.DisplayName == "Supplier Transmittal Number" )

							attrData.( attr.ID ).Values[1] = 'text' //fix

						end

						if ( attr.DisplayName == "Supplier Name" )

							rec = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDataByGid(
									prgCtx,
									attr.DictionaryTableName,
									'Attr_Description',
									status.transHeaderData.Supplier )

							if rec.ok

								recval = rec.value.Attr_RecordID
								attrData.( attr.ID ).Values[1] = recval

							else

								//error

							end

						end

						if ( attr.DisplayName == "PO Number" )

							rec = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDataByGid(
									prgCtx, attr.DictionaryTableName, 'Attr_Code', status.transHeaderData.PO )

							if rec.ok

								recval = rec.value.Attr_RecordID
								attrData.( attr.ID ).Values[1] = recval

							else

								//error

							end

						end

						if ( attr.DisplayName == "Project" )

							recval = status.transHeaderData.ProjectID
							attrData.( attr.ID ).Values[1] = recval

						end

						if ( attr.DisplayName == "DDM ID" )

							attrData.( attr.ID ).Values[1] = status.idDDM

						end

						if ( attr.DisplayName == "VDRID" )

							attrData.( attr.ID ).Values[1] = transmittalID

						end

						if ( attr.DisplayName == "Issue Reason" )

							rec = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDataByGid(
									prgCtx,
									attr.DictionaryTableName,
									'Attr_Code',
									status.transHeaderData.IssueReason )

							if rec.ok

								recval = rec.value.Attr_RecordID
								attrData.( attr.ID ).Values[1] = recval
								
							else

								//error

							end

						end

					end

				end

				p.USERDATA.Content.RootSet.ValueTemplate.Values[1] = attrData

			end

		end
		
		//start wf
		if rtnVal.ok
			status = $WebWork.WFPkg.StartWorkflow( prgCtx, mapInfo, settings.MainWFID)
			if IsError(status) || !(status.ok)
				rtnVal.ok = false
				rtnVal.ErrMsg = "Error starting WF"
			end
		end
		
		//.LOG("", "EDPM_WF_Errors_Log")
		
		return rtnVal
		
	end

end
