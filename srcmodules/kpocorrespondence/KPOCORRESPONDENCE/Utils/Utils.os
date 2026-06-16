package KPOCORRESPONDENCE::Utils

public object Utils inherits KPOCORRESPONDENCE::KpocorrespondenceRoot

	function Assoc GetDefaultSchedule(Integer UserID, Integer AgenID, String AgenName = Undefined)
		
		Assoc sched = Assoc.CreateAssoc()
		
		sched.UserID 	= UserID					// user who owns the agent
		sched.AgentID 	= AgenID					// the agents id
		sched.MonthMask = 0							// not used
		sched.DayMask 	= 127						// every day
		sched.HourMask 	= 4							// at 2 am
		sched.MinuteMask = 1
		sched.TimeZoneOffset = 0					// not used
		sched.Enabled = 0							// turn it of
		sched.ParamInt1 = 0							// Specify the parameter what the Agent need for
		sched.ParamInt2 = undefined
		sched.ParamStr3 = undefined
		sched.ParamStr4 = undefined
		sched.NextTime = undefined
		sched.ReportID = undefined
		sched.ReportOptions = undefined
		sched.TransportID = undefined
		sched.MsgAddress = undefined
		sched.MsgType = undefined
		sched.AgentName  = AgenName
		
		return sched
	end
	
	// copied whith modify from sscommon
	function List GetListAllSubNodeIDs( Object prgCtx, Integer id)
		
		Dynamic		dbResults, item
		Object		dbConnect		=	prgCtx.fDbConnect
		CAPICONNECT	LLConnect		=	dbConnect.fConnection
		List 		ret				=	{}
		String		query			=	"select t.DataID from DTreeAncestors t where t.AncestorID = :A1 and t.DataID <> :A2 and t.DataID > 0"
		
		if ( dbConnect.StartTrans() )
			dbResults = CAPI.Exec( LLConnect, query, id, id )
			dbConnect.EndTrans( IsNotError( dbResults ) )
		end
			
		if ( IsNotError( dbResults ) && Length( dbResults ) > 0 )
			for item in dbResults
				/*node = DAPI.GetNodeByID( Ses, DAPI.BY_DATAID, item.DataID );
				if ( IsNotError( node ) && IsDefined( node ) )
					Ret = {@Ret, node}
				end
				*/
				Ret = {@Ret, item.DataID}
			end
		else
			Ret = {}
		end
		
		return Ret
	end
	
	function void AgentLog(String errMsg, String logFileName)
		
		File			logFile
		Dynamic			result
		String			writeStr
		// check wether the file exists
		if ( File.Exists( logFileName ) )
			logFile = File.OpenStream( logFileName, File.AppendMode )
		else
			if ( File.Create( logFileName ) )
				logFile  = File.OpenStream( logFileName, File.WriteMode)
			end
		end
		
		writeStr = Date.DateToString(Date.Now(), "%d.%m.%Y %H:%M:%S ") + Str.Tab() + errMsg + Str.EOL()
		
		// write to log file
		if IsDefined( logFile ) && !IsError( logFile )
			result = File.Write( logFile, writeStr )
			if !IsError( result )
				if !( File.Close( logFile ) )
					echo( Str.Format( [DbWizAPI_ErrMsg.ErrorClosingLogFile1] , logFileName ) )
				end
			else
				File.Close( logFile )
				echo( Str.Format( [DbWizAPI_ErrMsg.ErrorWritingToLogFile1], logFileName ) )
				echo(result)
			end
		else
			echo(Str.Format( [DbWizAPI_ErrMsg.ErrorWritingToTheLogFileUnableToOpenFile1], logFileName ) )
			echo( logFile )
		end
	end
	
	function Assoc CreateAttachment(Object prgCtx, DAPINODE originalNode, String typ, Assoc fileInfo)
		Assoc retVal = Assoc.CreateAssoc()
		retVal.ok = false
		retVal.errMsg = 'Not implemended create util'
		
		//Use Admin context
		object admPrgCtx = $sscommon.Utils.GetAdminPrgCtx()
		
		Dynamic res, AttrData
		
		DAPINODE newNode
		Object WebNode = $WebNode.WebNodes.GetItem( 144 )
		Object llnode = WebNode.LLNode()
		
		//Get parent folder
		DAPINODE parentNode = DAPI.GetNodeByID(admPrgCtx.DapiSess(), DAPI.BY_DATAID, originalNode.pPARENTID)
		if IsError( parentNode )
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CannotGetParentNode] + " " + Str.String(parentNode)
			return retVal
		end
		DAPINODE	inheritNode = parentNode
		Assoc createInfo
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		String tempName = originalNode.pNAME + "_Temp" + Str.String(Math.Random(10000))
		res = llnode.NodeAlloc( parentNode, tempName, allocInfo, undefined )
		
		if (res.ok)
			newNode = res.node
			inheritNode = res.inheritNode
		else
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CannotAllocateNode] + " " + Str.String(res.errMsg)
			return retVal
		end
		createInfo.InheritNode = inheritNode
		
		// Get AttrData of original
		res = $DOCTEMPLATES.Util.GetCategoriesForNode( admPrgCtx, originalNode, TRUE )
		If !res.OK
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CannotGetOriginalCategories] + " " + Str.String(res.errMsg)
			return retVal
		end
		AttrData = res.AttrData	
		
		//read settings
		res = CAPI.IniGet( admPrgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'CorrSettings' )
		
		if IsUndefined( res ) or IsError( res )
			DAPI.DeleteNode(newNode) 
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.ReadCorrSettings] + Str.String(res.errMsg)
			return retVal
		end
		
		Integer categoryID 	= res.categoryID
		Integer profileTypeAttrID 	= res.profileTypeAttrID
		//Integer ATSProcessAttrID 	= res.ATSProcessAttrID
		Integer attNumID			= res.attNumID
		List attrsForCopy			= res.AttrsForCopy
		
		Assoc origValues = $SSCOMMON.Utils.GetAttrValues(AttrData, categoryID)
		if Length(Assoc.Keys(origValues)) == 0
			retVal.ok = false
			retVal.errMsg = "Cannot parse category"
			return retVal
		end
		
		Integer attrID, attrIDinSet
		
		for attrID in Assoc.Keys(origValues)
			if !(attrID in attrsForCopy)
				//clear value
				if Type(origValues.(attrID)[1]) == Assoc.AssocType
					Assoc newCleanSet = Assoc.Copy(origValues.(attrID)[1])
					for attrIDinSet in Assoc.Keys(newCleanSet)
						if !(attrIDinSet in attrsForCopy)
							newCleanSet.(attrIDinSet).Values[1] = Undefined
						end
					end
					$SSCOMMON.Utils.SetAttrValue(AttrData, categoryID, attrID, newCleanSet)
				else
					$SSCOMMON.Utils.SetAttrValue(AttrData, categoryID, attrID, Undefined)//now not work for multiline attrs
				end
			end
		end
		
		//Update category "correspondance profile", "Profile type"
		$SSCOMMON.Utils.SetAttrValue(AttrData, categoryID, profileTypeAttrID, typ)
		
		//Clear subDrawing (Att#)
		//$SSCOMMON.Utils.SetAttrValue(AttrData, categoryID, attNumID, Undefined)
		
		createInfo.AttrDataObj = AttrData
		
		// Create the node (finally!)
		res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
		if (!res.ok)
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CannotCreateNode] + " " + Str.String(res.errMsg)
			return retVal
		end
		retVal.value = newNode
		
		//Add version
		Assoc versionInfo  = Assoc.CreateAssoc()
		versionInfo.filename = fileInfo.fileSelect_filename
		//versionInfo.fileType = fileInfo.pFileType //determined automatically
		versionInfo.mimeType = fileInfo.fileSelect_content_type
		versionInfo.VersionFile = fileInfo.fileSelect
		versionInfo.platform = DAPI.PLATFORM_WINDOWS
		/*
		if ( llNode.IsMajorMinorNode(  prgCtx.DSession(), newNode ) )
			versionInfo.IsMajorVersion = TRUE
		end
		*/
		res = llNode.NodeAddVersion( newNode, versionInfo )
		if (!res.ok)
			DAPI.DeleteNode(newNode) 
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CannotCreateVersion] + " " + Str.String(res.errMsg)
			return retVal
		end
		
		Record parRec = RecArray.CreateRecord( {'DataID', 'SubType'}, { originalNode.pParentID, originalNode.pSubType } )
		$Classification.ClassificationUtils.CopyItemClassifications( 	admPrgCtx, \
																		originalNode.pID, \
																		newNode.pID,
																		parRec)
		//Create xReference
		res = .CreateXReference(prgCtx, originalNode.pID, newNode.pID, "CORRESP_ATTACHMENT", '')
		if !res.OK
			DAPI.DeleteNode(newNode) 
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CreateXReferense] + Str.String(res.errMsg)
			return retVal
		end

		//Rename node
		// Get AttrData of new node after generate new Complete # and  Att #
		res = $DOCTEMPLATES.Util.GetCategoriesForNode( admPrgCtx, newNode, TRUE )
		If !res.OK
			DAPI.DeleteNode(newNode) 
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CannotGetNewnodeCategories] + " " + Str.String(res.errMsg)
			return retVal
		end
		AttrData = res.AttrData
		
		res = $SSCOMMON.Utils.GetAttributeValueFromCategory(AttrData, categoryID, attNumID)
		
		Assoc langs = Assoc{}
		Dynamic rec
		for rec in originalNode.pMultilingual
			langs.(rec.LanguageCode) = rec.Name + "_" + Str.String(res[1])
		end
		
		res = DAPI.RenameNode(newNode, langs)
		if IsError( res )
			DAPI.DeleteNode(newNode) 
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.RenameNode] + Str.String(res.errMsg)
			return retVal
		end	
		
		//Copy Permissions
		res = $PMEDOCATTACHMENTS.Utils.CopyPermissions( admPrgCtx, newNode.pID, originalNode.pID )
		If !res.OK
			DAPI.DeleteNode(newNode) 
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CopyPermissions] + " " + Str.String(res.errMsg)
			return retVal
		end
		
		retVal.ok = true
		return retVal
	end
	
	function Assoc CreateXReference(Object prgCtx, Integer nodeID, Integer xNodeID, String refType, String comments = '')
		Assoc retVal = Assoc.CreateAssoc()
		retVal.ok = false
		retVal.errMsg = UNDEFINED
		
		Dynamic			dbResults, res
		String			sqlStatement
		DAPISESSION		dSession = prgCtx.DapiSess()
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		DAPINODE 		node= DAPI.GetNodeByID(dSession, DAPI.BY_DATAID, nodeID)
		DAPINODE 		xNode= DAPI.GetNodeByID(dSession, DAPI.BY_DATAID, xNodeID)
		
		if ( IsError( node ) || IsError( xNode ) )
			retVal.ok = FALSE
			retVal.errMsg = [RECMAN_ERRORS.CannotGetNode]
			return retVal
		end
		
		sqlStatement = "SELECT * FROM RM_DocXRef WHERE DataID =:A1 AND DocXRefTyp=:A2 AND XDataID=:A3"
		dbResults = CAPI.Exec( LLConnect, sqlStatement, nodeID, refType, xNodeID )
		
		if ( !IsError( dbResults ) && Length( dbResults ) > 0 )
			retVal.ok = FALSE
			retVal.errMsg = [RecMan_Label.CrossReferenceAlreadyExist]
			return retVal
		end	
		
		Assoc	xRefInfo
		xRefInfo.Node = node
		xRefInfo.xNode = xNode
		xRefInfo.DocXRefTyp = refType
		xRefInfo.xComments = comments
					
		res = $RecMan.RIMSUtils.CreateXReference( prgCtx, xRefInfo )
			
		if ( !res.ok )
			retVal.ok = FALSE
			retVal.errMsg = res.errMsg
			return retVal
		end	
		
		retVal.ok = true
		return retVal
	end
	
	function Assoc GetAttrValues(Dynamic attrData, Integer categoryID)
		Assoc retVal = Assoc.CreateAssoc()
		
		Dynamic		catDefList,attrValueToSet
		//Loop over node categories
		for catDefList in Assoc.Keys( attrData.fDefinitions )
					
			// Check if category is right category to update
			if ( categoryID in catDefList)
			
				// Loop over category attributes
				for attrValueToSet in attrData.fData.( catDefList ).Values[ 1 ]
					retVal.(attrValueToSet.ID) = attrValueToSet.Values
				end
			end
		end
		return retVal
	end
	
	function Assoc SetAttrValue(Dynamic attrData, Integer categoryID, Integer attrID, Dynamic attrValue)
		Assoc retVal = Assoc.CreateAssoc()
		retVal.ok = false
		retVal.errMsg = UNDEFINED
		Dynamic		catDefList, attrValueToSet
		//Loop over node categories
		for catDefList in Assoc.Keys( attrData.fDefinitions )
			
			// Check if category is right category to update
			if ( categoryID in catDefList)
			
				// Loop over category attributes
				for attrValueToSet in attrData.fData.( catDefList ).Values[ 1 ]
				
					// if found right attribute
					if (attrValueToSet.ID == attrID)
						attrValueToSet.Values = { attrValue }
					end
				end
			end
		end
		
		retVal.ok = true
		return retVal
	end
	
	function Assoc GetXReferenses(Object prgCtx, Integer dataID, String XRefType)
		Assoc retVal = Assoc.CreateAssoc()
		retVal.ok = false
		retVal.errMsg = UNDEFINED
		Dynamic			dbResults
		String			sqlStatement
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		
		sqlStatement = 	"select r.XDataID from RM_DocXRef r " + \
						" inner join DTreeCore dt on dt.DataID = r.XDataID" + \ //check existing node
						" where r.DataID = :A1 " + \
 						" and UPPER(r.DocXRefTyp) = UPPER(:A2) and dt.Deleted != 1"
		dbResults = CAPI.Exec( LLConnect, sqlStatement, dataID, XRefType)
		
		if IsError( dbResults )
			retVal.ok = FALSE
			retVal.errMsg = Str.String(dbResults)
			return retVal
		end
		
		retVal.value = RecArray.ColumnToList(dbResults, 'XDataID')
		retVal.ok = true
		return retVal
	end
	
	public function void tst()
		string url = "https://atstst/"
		echo( url[:5])
	end
	
	function Assoc HttpsRequest(	String host="", 
											String url="https://orgcharttst/Int/GetUserById/100000006", 
											String user="KIOAKSAI\\OrgChartService", 
											String password="CQ$9%QNg" )
		
		Socket	sock = Socket.Create()
				sock.pStreaming = true
		
		string	errMsg,
				auth =  "Basic " + Str.ToBase64( user + ":" + password )
		
		JavaObject wsClient;
		wsClient = JavaObject.New( "ru.kpopackage.RestCall", {} )
		if IsError(wsClient)
			errMsg = "JAVA ERROR. " + Str.String( wsClient )
			return Assoc{"ok":false, "errMsg":"JAVA ERROR. " + errMsg }
		end 
		Dynamic jRes = wsClient.InvokeMethod( "call", { url, auth } )
		if IsError(jRes)
			return Assoc{"ok":false, "errMsg":"JAVA ERROR. " + Str.String( jRes ) }
		else
			return Assoc{"ok":true, "errMsg":"", "data": jRes }
		end
	end
	
	public function Assoc SendToATS(Object prgCtx, Integer nodeID, String eventType)
		Assoc retVal = Assoc{"ok":true, "errMsg":Undefined}
		Dynamic res
		String logFile = "C:\OPENTEXT\logs\ATSLog.txt"
		String tempStr = ""
		
		res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'CorrSettings' )
				
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Cannot read settings 'kpocorrespondence'"
			return retVal
		end
		
		Assoc settings = Assoc.Copy(res)
		
		Boolean extendedLogging = settings.ATSExtendedLogging
		String URL 			= settings.ATSDocumentChanged
		String UserLogin 	= settings.ATSServiceUserLogin
		String UserPass 	= settings.ATSServiceUserPass
		String host = url[8:] //cut "http://"
		String protocol = Str.Lower( url[:5] )
		if( protocol != 'https' )
			protocol = Str.Lower( url[:4] )
		end
		host = Str.Elements(host, "/")[1]
		String body = "eventType=" + eventType + "&nodeId=" + Str.String(nodeID)
		Boolean OK = false
		
		tempStr += "Params: " + body
		
		Integer t1 = Date.Tick()
		String response
		if( protocol == "http" )
			response = $SSCOMMON.WebUtils.HttpRequest(	host,
													URL,
													80,
													"POST",
													UserLogin,
													UserPass,
													body )
		else
			assoc resp = .HttpsRequest(	"",
										URL + "?" + body,
										UserLogin,
										UserPass )
			response = resp.data
			if( response == '""' )
				response = "HTTP/1.1 200 OK"
			else
				response = resp.data
			end
		end
		
		Integer t2 = Date.Tick()
		
		String time = " Time: " + Str.String(t2 - t1) + "ms"
		tempStr += time
		retVal.ok = false
		if (Str.Locate(response, "HTTP/1.1 200 OK") != undefined)
			//Good news everyone!
			retVal.ok = true
			OK = true
			If (extendedLogging)
				tempStr += " Response: 200 OK"
			end
		elseif( response == "" )
			tempStr += " Response: is NULL"
		elseif( Str.Locate( response, "404 Not Found" ) != undefined )
			tempStr += " Response: 404 Not Found"
		elseif( Str.Locate( response, "Internal Server Error" ) != undefined) 
			tempStr += " Response: Internal Server Error: " + Str.EOL() + response
		elseif( Str.Locate( response, "Bad Request" ) != undefined) 
			tempStr += " Response: Bad Request"
		elseif( Str.Locate( response, "401 Unauthorized" ) != undefined )
			tempStr += " Response: 401 Unauthorized"
		else
			tempStr += " Response: unknown error: " + Str.EOL() + response
		end
		if extendedLogging || !OK
			$SSCOMMON.Utils.AgentLog( tempStr, logFile )
		end
		echo( "SendToATS: " + tempStr )
		return retVal
	end
	
	//
	function Assoc IsNodeIndexing(Object prgCtx, Integer dataID)
		
		Assoc retVal = Assoc.CreateAssoc()
		retVal.ok = false
		retVal.errMsg = UNDEFINED
		
		Dynamic			results
		String			sqlStatement
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT		LLConnect = dbConnect.fConnection
		
		sqlStatement = 	"select 1 from DTreeNotify where DataID = :A1"
		results = CAPI.Exec( LLConnect, sqlStatement, dataID )
				
		if IsError( results )
			retVal.ok = FALSE
			retVal.errMsg = Str.String(results)
			return retVal
		end	
		
		retVal.value = Length(results) > 0
		retVal.ok = true
		return retVal
	end
	
	function Assoc UpdateAttachment(Object prgCtx, List Attrs, Dynamic node)
		/*
		 * Update from original node attrs, only if they in copy settings
		 * 
		 */
		Assoc retVal = Assoc{"ok":true, "errMsg":Undefined}
		Dynamic res
		
		if Type(node) == IntegerType
			node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node)
		end
		
		//get original node
		res = .GetXReferenses(prgCtx, node.pID, "CORRESP_ORIGINAL")
		
		if !res.ok
			return res
		end
		
		DAPINODE originalNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, res.value[1])
		
		// Get AttrData of original
		res = $DOCTEMPLATES.Util.GetCategoriesForNode( PrgCtx, originalNode, TRUE )
		If !res.OK
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CannotGetOriginalCategories] + " " + Str.String(res.errMsg)
			return retVal
		end
		Dynamic origAttrData = res.AttrData	
		
		// Get AttrData of node
		res = $DOCTEMPLATES.Util.GetCategoriesForNode( PrgCtx, node, TRUE )
		If !res.OK
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CannotGetOriginalCategories] + " " + Str.String(res.errMsg)
			return retVal
		end
		Dynamic AttrData = res.AttrData	
		
		//read settings
		res = CAPI.IniGet( PrgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'CorrSettings' )
		
		if IsUndefined( res ) or IsError( res )
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.ReadCorrSettings] + Str.String(res.errMsg)
			return retVal
		end
		
		Integer categoryID 	= res.categoryID
		//Integer profileTypeAttrID 	= res.profileTypeAttrID
		//Integer ATSProcessAttrID 	= res.ATSProcessAttrID
		//Integer attNumID			= res.attNumID
		List attrsForCopy 			= res.AttrsForCopy
		
		Assoc origValues = $SSCOMMON.Utils.GetAttrValues(origAttrData, categoryID)
		if Length(Assoc.Keys(origValues)) == 0
			retVal.ok = false
			retVal.errMsg = "Cannot parse category"
			return retVal
		end
		
		Integer attrID, attrIDinSet
		//read attr "correspondance profile", "Profile type" from node
		//res = $SSCOMMON.Utils.GetAttrValues(AttrData, categoryID)
		//Dynamic typ = res.(profileTypeAttrID)[1]
		
		for attrID in Attrs
			if attrID in attrsForCopy
				$SSCOMMON.Utils.SetAttrValue(AttrData, categoryID, attrID, origValues.(attrID)[1])
			else
				//clear value
				if Type(origValues.(attrID)[1]) == Assoc.AssocType
					Assoc newCleanSet = Assoc.Copy(origValues.(attrID)[1])
					for attrIDinSet in Assoc.Keys(newCleanSet)
						if !(attrIDinSet in attrsForCopy)
							newCleanSet.(attrIDinSet).Values[1] = Undefined
						end
					end
					$SSCOMMON.Utils.SetAttrValue(AttrData, categoryID, attrID, newCleanSet)
				else
					$SSCOMMON.Utils.SetAttrValue(AttrData, categoryID, attrID, Undefined)//now not work for multiline attrs
				end
			end
		end
		
		
		//$SSCOMMON.Utils.SetAttrValue(AttrData, categoryID, profileTypeAttrID, typ)
		
		dynamic llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		res = llnode.NodeCategoriesUpdate( node, AttrData )
		
		return res
	end
end