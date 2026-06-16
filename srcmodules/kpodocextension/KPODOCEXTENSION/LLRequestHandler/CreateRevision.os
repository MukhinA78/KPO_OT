package KPODOCEXTENSION::LLRequestHandler

public object CreateRevision inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	
	override boolean fEnabled = True
	
	override function Dynamic Execute( \
			dynamic		ctxIn, \
			dynamic		ctxOut, \
			record		request )
			
		object prgCtx = .PrgSession() 
		boolean ok = true
		integer nodeID
		
		string headerString = "Pragma: no-cache" + Web.CRLF + \
									"Cache-Control: no-cache" + Web.CRLF + \
									"Content-Type: text/plain" + \
									( Web.CRLF + Web.CRLF )
		dynamic status
		string strr = ""
		CAPICONNECT cconn = prgCtx.fDbConnect.fConnection
		DAPINODE ReleaseNode
		
		//String fname = Str.format("%1revision_notif%2.log", $Kernel.SystemPreferences.GetPrefGeneral( "Logpath", "" ), System.ThreadIndex())
		//String path = $KERNEL.SystemPreferences.GetPrefGeneral( "Logpath", ".\\" ) + "\\" + fname
		//File f = File.open( fname, File.AppendMode );
		
		if Assoc.IsKey( Assoc.FromRecord( request ), "OBJ_ID") && IsDefined( request.OBJ_ID ) 
			nodeID = Str.StringToInteger( request.OBJ_ID )
			if !IsError( nodeID ) && IsDefined( nodeID )
				if Assoc.IsKey( Assoc.FromRecord( request ), "REVISION_CODE") && IsDefined( request.REVISION_CODE )
					if !Assoc.IsKey( Assoc.FromRecord( request ), "NextURL") || !IsDefined( request.NextURL )
						ok = False
						strr = "error: " + "You should define parameter 'NextURL'"
					end
				else
					ok = False
					strr = "error: " +  "You should define parameter 'REVISION_CODE'"
				end
			else
				ok = False
				strr = "error: " + "You should correctly define parameter 'OBJ_ID'"
			end
		else
			ok = False
			strr = "error: " + "You should define parameter 'OBJ_ID'"
		end
		
		/*
		date revisionDate
		if Assoc.IsKey( Assoc.FromRecord( request ), "REVISION_DATE") && IsDefined( request.REVISION_DATE ) 
			revisionDate = Date.StringToDate( request.REVISION_DATE, "%d-%b-%Y" )
		end */
		
		string RevisionToSet = ""
		dynamic node, attrData, attrDataChildren, key
		assoc attrDefinition
		object llNode
		
		if ok
			node = DAPI.GetNodeByID( prgCtx.DapiSess(), nodeID )
			if IsError( node )
				ok = False
				strr = "error: " +  Error.ErrorToString( node )
			else
				llNode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubtype) 
				dynamic nodeCatData = llnode.NodeCategoriesGet( node )
				attrData = nodeCatData.AttrData  
			end
		end
		
		RevisionToSet = Str.Trim(request.REVISION_CODE)
		
		// Проверяем, что текущая ревизия которая уходит в историю имеет корректный номер
		if ok
			if(IsUndefined( RevisionToSet ) || ( RevisionToSet == "" ))
				ok = False
				strr = "error: " + "The revision code is not specified. Please check revision attribute value."
			end
		end
		
		/*
		// Проверка переданного кода ревизии
		string newRevision = request.REVISION_CODE
		if ok
			
			// Проверка что первый символ буква или 0, длина ровно 3 символа, вторые 2 символа - цифры
			if ( Str.Spn( Str.Upper(newRevision ), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' ) != 1 && newRevision[1] != '0') || \
				length(newRevision) != 3 || isUndefined(Str.StringToInteger(newRevision[2:3]) )
				ok = false;
				strr = "error: " +  Str.format( "Wrong revision number '%1': it should be in format 'X01' where 'X' - is any letter or '0', '01'- any number", request.REVISION_CODE )
			end
			
			// Проверка что текущая ревизия не совпадает с новой
			if ok
				if Str.ReplaceAll(RevisionToSet, '~', '') == newRevision
					ok = false
					strr = "error: " +  Str.format( "Revision '%1' is already exists", request.REVISION_CODE )
				end
			end
			
			// Проверка что среди исторических ревизий нет новой
			assoc result
			integer MaxRevNumWithLetter
			if ok
				result = $LLIApi.ReleasePkg.ReleasesGet( node )
				MaxRevNumWithLetter = 0
				if !result.ok
					ok = false
					strr = "error: " + result.errMsg
				end
			end
			
			if ok
				DAPINODE revision
				// Поиск максимального номера ревизии среди исторических ревизий и сравнение с новой ревизией
				for revision in result.Releases
					if Str.replaceAll(revision.pName, '~', '')[1] == request.REVISION_CODE[1] && Str.Spn( Str.Upper( request.REVISION_CODE[1] ), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' ) == 1
						MaxRevNumWithLetter = Str.StringToValue( Str.replaceAll(revision.pName,'~','')[2:3] ) > MaxRevNumWithLetter ? Str.StringToValue( revision.pName[2:3] ) : MaxRevNumWithLetter
					end
					if Str.replaceAll(revision.pName,'~','') == newRevision
						ok = false
						strr = "error: " +  Str.format( "Revision '%1' is already exists", request.REVISION_CODE )
						break
					end
				end
				// Сравнение исторического максимума с текущей ревизией
				if ok and (RevisionToSet[1] == request.REVISION_CODE[1] and Str.Spn( Str.Upper( request.REVISION_CODE[1] ), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' ) == 1)
					MaxRevNumWithLetter = Str.StringToValue( RevisionToSet[2:3] ) > MaxRevNumWithLetter ? Str.StringToValue( RevisionToSet[2:3] ) : MaxRevNumWithLetter
				end
			end
			
		end */
		
		// Проверить, если есть трансмиттал на документе не в статусе closed, то это ошибка
		/*
		if ok
			String sql = "select td.status from TRANS_TRANSMITTAL_HISTORY th"+\
						" inner join TRANS_DATA td on td.TRANS_ID=th.TRANS_ID"+\
						" inner join NCOC_DOCUMENTSFORM tf on tf.VOLUMEID=th.TRANS_ID"+\
						" inner join DTree dt on dt.dataid=tf.DATAID and tf.VERSIONNUM=dt.VERSIONNUM"+\
						" where th.RELEASE_ID=:p and tf.NAME=:p and tf.REVISION=:p and td.status<>7";
			Dynamic dbr
			dbr = Capi.exec(prgCtx.fDBConnect.fConnection, sql, node.pID, node.pName, newRevision)
			if isError(dbr)
				ok = false
				strr = "error: Error check transmittals status.Error: Sql error"
			end
			if ok && length(dbr)>0
				ok = false
				strr = "error: There are open transmittals"
			end
		end */
		
		//--------------------------------------------------------------------------------------------------------------------------------
		// Start revision creation transaction
		//--------------------------------------------------------------------------------------------------------------------------------
		CAPI.StartTransaction( cconn )
		
		//1. Update node attributes
		if ok
			boolean updateCategories = false
			for key in Assoc.Keys( attrData.fDefinitions )
				attrDataChildren = attrData.fDefinitions.( key ).Children
				for attrDefinition in attrDataChildren
					if attrDefinition.DisplayName == [KPODOCEXTENSION_ATTRNAME.Revision] and attrDefinition.Type == $AttrTypeStringField
						attrData.fData.( key ).Values[ 1 ].( attrDefinition.ID ).Values = { RevisionToSet }
						updateCategories = True
					end
					if attrDefinition.DisplayName == [KPODOCEXTENSION_ATTRNAME.RevisionNumber] and attrDefinition.Type == $AttrTypeInteger
						attrData.fData.( key ).Values[ 1 ].( attrDefinition.ID ).Values = { Str.StringToInteger(RevisionToSet[2:]) }
						updateCategories = True
					end
				end
			end
			dynamic result
			if updateCategories
				result = llnode.NodeCategoriesUpdate(node, attrData)
				if !result.ok
					ok = false
					strr = "error: " + Str.Format( "Error updating categories for document %3(%2)", request.REVISION_CODE, node.pID, node.pName )
				end
			else
				ok = false
				strr = "error: " + Str.Format( "Error setting Revison %1 for document %2 %3", request.REVISION_CODE, node.pID, node.pName )
			end
		end
		
		// 2. Generate cover sheet for supplier and vendor documents
		if ok
			assoc res = KPODOCEXTENSION::Utils::SysUtils.isControlledByType(prgCtx, node.pID, {"CON1", "VEN"})
			if res.ok and res.value
				res = KPODOCEXTENSION::UTILS::DocUtils.generateCoverSheet(prgCtx, node)
				if !res.ok
					ok = false
					strr = "error: " +  res.errMsg
				end
				DAPI.UpdateNode(node, false)
			end
		end
		
		// 3. Create revision
		if ok
			if IsDefined(RevisionToSet) and (RevisionToSet != "")
				status = $LLIAPI.ReleasePkg.ReleaseCreate(node, $TypeRelease, RevisionToSet)
				if !status.ok
					ok = false
					strr = "error: " +  status.errMsg
				else
					ReleaseNode = status.ReleaseNode
					if IsError(ReleaseNode)
					
					end
				end
			end
		end
		
		// 4. Обработка трансмитталов
		/*
		if ok
			Dynamic item, startTrans, Result
			String query
			Dynamic recordset
			
			// Переносим трасмитталы привязанные к компаунду (transmittal_history) на созданный узел
			if ok&&IsDefined( RevisionToSet ) && ( RevisionToSet <> "" )
				query = " select * from trans_transmittal_history where Release_ID = Data_ID and Data_ID = " + Str.Format( "%1",  node.pID )
				recordset = CAPI.Exec( cconn, query )
				if ok && !IsError( recordset ) && ( Length( recordset ) > 0 )
					for item in recordset
						query = "UPDATE trans_transmittal_history SET Release_ID = :A1, VerType = :A2 WHERE Data_ID = :A3 and Trans_ID = :A4 and Release_ID = :A5"
						startTrans = CAPI.StartTransaction( cconn )
						if ( IsError (startTrans) )
							ok=false
							strr = "error: " +  "Error setting revision id in the table trans_transmittal_history for document: " + Error.ErrorToString( startTrans )
						else
							Result = CAPI.Exec( cconn, query, ReleaseNode.pID, ReleaseNode.pType, node.pID, item.Trans_ID,  node.pID )
							if ( isError( Result ) )
								ok=false
								CAPI.EndTransaction( cconn, CAPI.rollback )
								strr = "error: " +  "Error setting revision id in the table trans_transmittal_history for document: " + Error.ErrorToString( Result )
							else
								CAPI.EndTransaction( cconn, CAPI.COMMIT )
							end
						end
					end
				end
			end
			if ok
				status=ncocdOCEXTENTION::rootObjects::DocUtils.reassignTransmittalsToNode(prgCtx,node,ReleaseNode)
				if(!status.ok)
					ok=false
					strr = Str.format("error: " +  "Error moving historical transmittal for document %1(%2). Error:%3",node.pName,node.pId,status.errMsg)
				end
			end
		end */
		
		if !ok
			CAPI.EndTransaction(cconn, CAPI.Rollback)
		else
			CAPI.EndTransaction(cconn, CAPI.Commit)
		end
		//--------------------------------------------------------------------------------------------------------------------------------
		// End revision creation transaction
		//--------------------------------------------------------------------------------------------------------------------------------
		
		//.fLocation = request.nextURL
		//File.write(f, Str.format("%1: End revision create docID %2 ", Date.DateToString( Date.now(), "%Y-%m-%d %H:%M:%S" ), node.pID))
		//File.Close( f )
		
		Web.Write( ctxOut, headerString + strr + ( Web.CRLF + Web.CRLF ) )
		
		if ( Type( ctxOut ) == Socket.SocketType )
			Socket.Close( ctxOut )
			.fSocketClosed = TRUE
		end
		
		return Undefined
	end
	
end
