package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public Object transmittalExtData inherits KPOTRANSMITTALEXTENSION::LLRequestHandler

	override	String	fFuncPrefix = 'kpotransext'
	override	String	fHTMLFile = 'transmittal_extdata.html'
	override	Boolean	fEnabled = TRUE
	
				Integer	fTransmittalID
				Assoc	fReturnValues	

	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Object		prgCtx = .fPrgCtx
		Object		dbConnect = prgCtx.fDBConnect	
		Dynamic		resultSQL, status
		String		textSQL
		Assoc		rtnVal
		Integer		transmittalID
		DAPINODE	transmittal
		
		rtnVal.errMsg = ''
		rtnVal.ok = true
		
		.fTransmittalID = Str.StringToInteger(request.transID) //for test 8609794
		
		transmittalID = .fTransmittalID
		
		//get transmittal compound docs list
					
		textSQL = "select distinct CD.RevisionID as id ,CDDT.Name as text, 'true' as leaf" + \
					" from KPO_EDPM_Transmittal_Audit_Docs CD" + \
					" inner join KPO_EDPM_Transmittal_Audit TR on TR.ID = CD.AuditID" + \
					" inner join DTree CDDT on CDDT.DataID = CD.DocID" + \
					" where TR.NodeID = %1"			
					
		textSQL = Str.Format(textSQL, .fTransmittalID)	
				
		resultSQL = CAPI.Exec(dbConnect.fConnection,textSQL)
		
		if isError( resultSQL )
			.fError = Str.Format("Cannot get list of compound documents. Error text: %1", Error.ErrorToString(resultSQL)) //TODO properties file
			return Undefined
		end
		
		rtnVal.docs = resultSQL
		
		status = $KPOTransmittalExtension.TransUpdateUtils.GetTransmittalHeaderData(prgCtx,transmittalID)
		
		if !( status.ok )
			.fError = Str.Format("Cannot get Transmittal header data. Error text: %1", status.errMsg) //TODO properties file
			return Undefined
		end	
		
		rtnVal.idDDM = status.idDDM
		rtnVal.transHeaderData = Assoc.CreateAssoc()
		rtnVal.transHeaderData = status.transHeaderData
		
		textSQL = "select Name from DTreeCore where DataID = %1"
		textSQL = Str.Format(textSQL, rtnVal.idDDM)
		resultSQL = CAPI.Exec(dbConnect.fConnection,textSQL)
		
		if isError( resultSQL )
			
			rtnVal.ok = false
			rtnVal.errMsg = Error.ErrorToString(resultSQL)
			.fError = Str.Format("Cannot get DDM name. Error text: %1", rtnVal.errMsg) //TODO properties file
			
			return Undefined
		end
		
		rtnVal.nameDDM = resultSQL[1].Name

		.fReturnValues = rtnVal 

		return Undefined

	end


	override function SubclassExecuteComponents()
		
		Assoc		guiComponents = .fGUIComponents
		Object		pageManager = .GetPageManager()
		String		img = .Img()
		
		guiComponents.Search.SetIsEnabled( false )
		
		guiComponents.Title.SetPictogram( img + 'kpotransmittalextension/task_large.gif' )
		guiComponents.Title.SetPictogramAlt( "Transmittal's Extended Data" )
		guiComponents.Title.SetTitle1( "Transmittal's Extended Data" )
		guiComponents.Title.SetBGIMage( img + "defaultheader.gif" )
		
		guiComponents.Title.SetUserNameDisplay( TRUE )
		
		guiComponents.Title.fChicklet = 1
		
		Object  	livelink  = guiComponents.livelink
		
		pageManager.SetTitleString( "Transmittal's Extended Data" )
		livelink.SetContentHTMLFile( .TemplatePrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { livelink } )
		

	end

end
