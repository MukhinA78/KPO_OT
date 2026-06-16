package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public Object checkDDM inherits KPOTRANSMITTALEXTENSION::LLRequestHandler

	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {\
		{ 'transmittalID', IntegerType, 'transmittalID', FALSE },
									   { 'idDDM', IntegerType, 'idDDM', FALSE },
									   { 'ProjectID', IntegerType, 'ProjectID', FALSE }

		}

	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )

		Object      prgCtx = .fPrgCtx
		Object      dbConnect = prgCtx.fDBConnect
		Assoc       rtnVal
		Integer     transmittalID, idDDM, ProjectID, discID
		Dynamic     status
		DAPINODE    node


		rtnVal.errMsg = ''
		rtnVal.ok = TRUE

		if ( IsFeature( request, 'transmittalID' ) && IsFeature( request, 'idDDM' ) && IsFeature( request, 'ProjectID' ) )

			transmittalID = request.transmittalID
			idDDM = request.idDDM
			ProjectID = request.ProjectID
			//TODO .fError

		end

		node = DAPI.GetNodeByID( prgCtx.DapiSess(), transmittalID )

		//get task table by Transmittal
		Dynamic     resSQL, rec
		String      textSQL
		Assoc       transOldTable = Assoc.CreateAssoc()
		Assoc       discData = Assoc.CreateAssoc()

		textSQL = "Select distinct DT.Name as 'DocName'" + \
			" ,D.DocID" + \
			" ,A.TaskID" + \
			" ,A.RoleCode" + \
			" ,R.DisciplineID" + \
			" ,RT.Name as 'Discipline'" + \
			" ,A.ID as 'AuditID'" + \
			" ,D.RevisionID" + \
			" from KPO_EDPM_Transmittal_Audit_Docs D" + \
			" inner join KPO_EDPM_Transmittal_Audit A on A.ID=D.AuditID and A.NodeID = %1 and A.isActual=1" + \
			" inner join DTree DT on DT.DataID = D.DocID" + \
			" inner join KPO_EDPM_Transmittal_Audit_Recipients R on R.AuditID=D.AuditID" + \
			" left join DTree RT on RT.DataID=R.DisciplineID" + \
			" order by DT.Name"

		textSQL = Str.Format( textSQL, transmittalID )
		resSQL = CAPI.Exec( dbConnect.fConnection, textSQL )

		if isError( resSQL )

			.fError = Str.Format(
						"Cannot get transmittal tasklist. Error text: %1",
						Error.ErrorToString( resSQL ) ) //TODO properties file

			return Undefined

		end

		//convert RecArray to Assoc	

		for rec in resSQL

			if !( isFeature( transOldTable, rec.DocName ) )

				transOldTable.( rec.DocName ) = Assoc.CreateAssoc()
				transOldTable.( rec.DocName ).ID = rec.DocID
				transOldTable.( rec.DocName ).Name = rec.DocName
				transOldTable.( rec.DocName ).RevisionID = rec.RevisionID
				transOldTable.( rec.DocName ).Found = FALSE
				transOldTable.( rec.DocName ).data = Assoc.CreateAssoc()

			end

			transOldTable.( rec.DocName ).data.( rec.Discipline ) = Assoc.CreateAssoc()
			transOldTable.( rec.DocName ).data.( rec.Discipline ).Role = rec.RoleCode
			transOldTable.( rec.DocName ).data.( rec.Discipline ).TaskID = rec.TaskID
			transOldTable.( rec.DocName ).data.( rec.Discipline ).AuditID = rec.AuditID
			transOldTable.( rec.DocName ).data.( rec.Discipline ).DisciplineID = rec.DisciplineID
			//end
			if !( isFeature(discData, rec.Discipline) )
				discData.(rec.Discipline) = Assoc.CreateAssoc()
				discData.(rec.Discipline).Roles = Assoc.CreateAssoc() 
				discData.(rec.Discipline).DisciplineID = rec.DisciplineID
			end
			
			if !( isFeature( discData.(rec.Discipline).Roles, rec.RoleCode ) )
				discData.(rec.Discipline).Roles.(rec.RoleCode) = Assoc.CreateAssoc()
				discData.(rec.Discipline).Roles.(rec.RoleCode).data = Assoc.CreateAssoc()
			end
			
			discData.(rec.Discipline).Roles.(rec.RoleCode).TaskID = rec.TaskID
			discData.(rec.Discipline).Roles.(rec.RoleCode).AuditID = rec.AuditID
			discData.(rec.Discipline).Roles.(rec.RoleCode).Event = 'no'
			discData.(rec.Discipline).Roles.(rec.RoleCode).data.(rec.DocName) = rec.DocID
			
		end
		
		//get matrix by DDM file
		Assoc       transNewTable, settings
		DAPINODE    nodeDDM
		Object      dapiCtx
		DAPIVERSION versDDM

		status = $LLIAPI.NodeUtil.FindDapiCtx( node )
		dapiCtx = status.DapiCtx

		status = CAPI.IniGet( prgCtx.fDBConnect.fLogin, 'KPOTransmittalExtension', 'GeneralSettings' )

		if ( isError( status ) || isUnDefined( status ) )

			return Undefined

		end

		settings = status

		Integer     idxDoc = settings.DDMDocColumn,
					idxDiscipFirst = settings.DDMDisciplineFirstColumn,
					idxHeaderRow = settings.DDMDisciplineRow

		nodeDDM = DAPI.GetNodeByID( dapiCtx.fSession, idDDM )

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

		////////////////////////////
		Object      fileReader
		String      uuid, fmpath
		List        l, DDM
		Integer     row
		Boolean     found, ok = TRUE, isFind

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

		//check documents

		Assoc       docAssoc, discAssoc
		Integer     n, m
		List        discList, disc

		transNewTable.data = RecArray.Create(
			{ 'docname', 'discipline', 'role', 'event', 'taskid', 'auditid', 'docid', 'disciplineid', 'revisionid' } )

		n = idxDiscipFirst
		m = idxHeaderRow

		Dynamic     DDMn = DDM[m]
		Dynamic     docName, discName, discColumn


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

			if isFeature( transOldTable, docName ) // if docs list in DDM is constant

				docAssoc = transOldTable.( docName ).data
				transOldTable.( docName ).Found = TRUE

				for disc in discList

					discName = disc[1]
					discColumn = disc[2]
					
					status = $KPOTransmittalExtension.TransUpdateUtils.CheckDiscipline(
								prgCtx,
								discName,
								ProjectID )

					if !( status.ok )

						return Undefined

						//TODO .fError	
		
					end
					
					if !( isFeature(discData, discName) )
						discData.(discName) = Assoc.CreateAssoc()
						discData.(discName).Roles = Assoc.CreateAssoc()
						Dynamic res = $RECIPIENTS.Utils.GetContactIDFromName(prgCtx, discName)
						discData.(discName).DisciplineID = res.dataID
					end
					discData.(discName).users = status.discipline.users
					discID = status.discipline.Attr_RecordID

					if ( isDefined( DDMn[discColumn] ) )

						if ( isFeature( docAssoc, discName ) ) //check if in old

							discAssoc = docAssoc.( discName )

							if ( ( DDMn[discColumn] == 'A' ) || 
									( DDMn[discColumn] == 'R' ) || 
									( DDMn[discColumn] == 'F' ) || 
									( DDMn[discColumn] == 'I' ) )

								if !( DDMn[discColumn] == discAssoc.Role ) //if role is equal do nothing

									RecArray.AddRecord(
										transNewTable.data,
										{ docName, discName, discAssoc.Role, 'remove', transOldTable.(docName).data.(discName).TaskID, transOldTable.(docName).data.(discName).AuditID, transOldTable.( docName ).ID, discID, transOldTable.( docName ).RevisionID } )
									RecArray.AddRecord(
										transNewTable.data,
										{ docName, discName, DDMn[discColumn], 'add', transOldTable.(docName).data.(discName).TaskID, transOldTable.(docName).data.(discName).AuditID, transOldTable.( docName ).ID, discID, transOldTable.( docName ).RevisionID } )
										
									Assoc.Delete(discData.(discName).Roles.(discAssoc.Role).data, docName)
										
									if ( Length( discData.(discName).Roles.(discAssoc.Role).data ) > 0 )
										discData.(discName).Roles.(discAssoc.Role).Event = 'edit'
									else
										discData.(discName).Roles.(discAssoc.Role).Event = 'remove'
									end

									if !( isFeature( discData.(discName).Roles, DDMn[discColumn] ) )
										discData.(discName).Roles.(DDMn[discColumn]) = Assoc.CreateAssoc()
										discData.(discName).Roles.(DDMn[discColumn]).data = Assoc.CreateAssoc()
										discData.(discName).Roles.(DDMn[discColumn]).Event = 'new'
									end
									
									if ( discData.(discName).Roles.(DDMn[discColumn]).Event <> 'new' )
										discData.(discName).Roles.(DDMn[discColumn]).Event = 'edit'
									end
									
									discData.(discName).Roles.(DDMn[discColumn]).data.(docName) = transOldTable.( docName ).ID

								end

							else //if role was deleted

								RecArray.AddRecord(
									transNewTable.data,
									{ docName, discName, discAssoc.Role, 'remove', discData.(discName).Roles.(discAssoc.Role).TaskID, discData.(discName).Roles.(discAssoc.Role).AuditID, transOldTable.( docName ).ID, discID, transOldTable.( docName ).RevisionID } )
									
								Assoc.Delete(discData.(discName).Roles.(discAssoc.Role).data, docName)
								if ( Length(discData.(discName).Roles.(discAssoc.Role).data) > 0 )
									discData.(discName).Roles.(discAssoc.Role).Event = 'edit'
								else
									discData.(discName).Roles.(discAssoc.Role).Event = 'remove'
								end

							end

						else //if new

							if ( ( DDMn[discColumn] == 'A' ) || 
									( DDMn[discColumn] == 'R' ) || 
									( DDMn[discColumn] == 'F' ) || 
									( DDMn[discColumn] == 'I' ) )

								RecArray.AddRecord(
									transNewTable.data,
									{ docName, discName, DDMn[discColumn], 'add', 0, 0, transOldTable.( docName ).ID, discID, transOldTable.( docName ).RevisionID } )
								
								/*if !( isFeature(discData, discName) )
									discData.(discName) = Assoc.CreateAssoc()
								end*/
									
								if !( isFeature( discData.(discName).Roles, DDMn[discColumn] ) )
									discData.(discName).Roles.(DDMn[discColumn]) = Assoc.CreateAssoc()
									discData.(discName).Roles.(DDMn[discColumn]).data = Assoc.CreateAssoc()
									discData.(discName).Roles.(DDMn[discColumn]).Event = 'new'
								end
								
								if ( discData.(discName).Roles.(DDMn[discColumn]).Event <> 'new' )
									discData.(discName).Roles.(DDMn[discColumn]).Event = 'edit'
								end
									
								discData.(discName).Roles.(DDMn[discColumn]).data.(docName) = transOldTable.( docName ).ID

							end

						end
						
					else
						
						if ( isFeature( docAssoc, discName ) ) //check if in old then remove

							discAssoc = docAssoc.( discName )
							if (discAssoc.Role != "I")
								RecArray.AddRecord(
									transNewTable.data,
									{ docName, discName, discAssoc.Role, 'remove', discData.( discName ).Roles.( discAssoc.Role ).TaskID, discData.( discName ).Roles.( discAssoc.Role ).AuditID, transOldTable.( docName ).ID, discID, transOldTable.( docName ).RevisionID } )
							end
							Assoc.Delete( discData.( discName ).Roles.( discAssoc.Role ).data, docName )

							if ( Length( discData.( discName ).Roles.( discAssoc.Role ).data ) > 0 )

								discData.( discName ).Roles.( discAssoc.Role ).Event = 'edit'

							else

								discData.( discName ).Roles.( discAssoc.Role ).Event = 'remove'
							end
						end	
					end

				end

			end

			m += 1

		end

		for rec in transOldTable

			if !( rec.Found )

				.fError = Str.Format( 'Document %1 missing in DDM', rec.Name )

				return Undefined

			end

		end

		rtnVal.data = transNewTable.data
		rtnVal.updateTasks = Assoc.CreateAssoc()
		rtnVal.updateTasks = discData
		/*rtnVal.updateTasks = RecArray.Create({"data"})
		RecArray.AddRecord(rtnVal.updateTasks, {discData})*/
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( rtnVal ) )

	end

end
