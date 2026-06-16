package KPODOCEXTENSION::LLRequestHandler

public object BulkPkgsQueueViewer inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	
	public Dynamic DataA
	public Dynamic DataB
	public Dynamic DataU
	public Integer CurUser
	public Date CurDate
	
	public String dtpckFrDt
	public String dtpckToDt
	public Date FilterFromDate
	public Date FilterToDate
	
	/*=== set queue params ===*/
	public 	Integer		fSetCount
	public	String		fTimeFrom
	public	String		fTimeTo
	
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fHTMLFile = 'BulkPkgsQueueViewer.html'
	
	override script Execute
		function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
			Object prgCtx = .PrgSession()
			Object dbconnect = prgCtx.fdbconnect
			
			CAPILOGIN login = dbconnect.fLogin
			
			Integer userid = prgCtx.USession().fUserId // current User ID
			.CurUser = userid
			
			Date theDateNow = Date.Now()
			.CurDate = theDateNow
			
			//load params
			String s = CAPI.IniGet(login, 'BulkUpload', 'setCount')
			if length(s) > 0
				.fSetCount = Str.StringToInteger(s)
			else
				.fSetCount = 9999999
			end
			.fTimeFrom = CAPI.IniGet(login, 'BulkUpload', 'timeFrom')
			.fTimeTo = CAPI.IniGet(login, 'BulkUpload', 'timeTo')
			
			/*=====================================================================*/
			/*======= Restart, Delete User Functions for BLKPKGQUEUE_VIEWER =======*/
			/*=====================================================================*/
			
			/*=== Proverka parametrov "action", "pkgnumber" s klienta ===*/
			if isFeature(request, "action") && isDefined(request.action) && \
				isFeature(request, "pkgnumber") && isDefined(request.pkgnumber)
				
				//String action = request.action // can be "delete", "restart" from client
				Integer pkgn = Str.StringToInteger(request.pkgnumber) // uniq PACKAGE_ID
				dynamic action = request.action
				switch action
					case "delete" // uslovie 1
					
						deleteOfQueue(  prgCtx, dbconnect, pkgn, request )
						if( isDefined( .fError ) )
							return undefined
						end
					end	
					case "restart" // -uslovie 2- PRODOLGENIE USLOVIE 1
					
						restart(  prgCtx, dbconnect, pkgn, request )
						if( isDefined( .fError ) )
							return undefined
						end
					end
					case "stop" 
						
						stop(  prgCtx, dbconnect, pkgn, request )
						if( isDefined( .fError ) )
							return undefined
						end
					end
					case "start" 
						
						start(  prgCtx, dbconnect, pkgn, request )
						if( isDefined( .fError ) )
							return undefined
						end
					end // uslovie 1 2 3 4
				end
			end // if IsFeature dlya proverki zaproshennix parametrov
		
			/*=== Select Tab A ===*/
			
			String TableSelectA = "select " + \ 
				"bpq.PACKAGE_ID, " + \
				"bpq.USERID, " + \
				"bpq.USERNAME, " + \
				"bpq.CREATE_DATE as CR_DT, " + \
				"bpq.START_DATE as ST_DT, " + \
				"bpq.END_DATE as END_DT, " + \
				"bpq.END_DATE as END_DT, " + \
				"case " + \
				"when bpq.STATUS='WAITING' then 'WAITING' " + \
				"when bpq.STATUS='ERROR' then 'ERROR' " + \
				"when bpq.STATUS='PROCESSED' then 'PROCESSED' " + \ 
				"when bpq.STATUS='PROCESSING' and ( CONVERT(DATETIME, '%1', 104)  - bpq.START_DATE > 1) then 'SKIPPED' " + \
				"when bpq.STATUS='PROCESSING' and (EXISTS (select * from EDPM_BULKPKGS_QUEUE bpq2 " + \
				"where bpq2.STATUS <> 'WAITING' and bpq2.START_DATE > bpq.START_DATE )  ) then 'SKIPPED' " + \
				"when bpq.STATUS='PROCESSING' then 'PROCESSING' " + \
				"when bpq.STATUS='STOPPED' then 'STOPPED' " + \
				"end STATUS, " + \
				"bpq.DOCUMENT_COUNT as DOC_CNT, " + \
				"bpq.SET_COUNT as SET_CNT, " + \
				"dt.Name as PKG_NAME, " + \
				"k.FirstName as FIRST_N, " + \
				"k.LastName as LAST_N " + \
				"from EDPM_BULKPKGS_QUEUE bpq " + \
				"inner join DTree dt on dt.DataID = bpq.PACKAGE_ID " + \
				"inner join KUAF k on k.ID = bpq.USERID " + \
				"where bpq.STATUS!= 'PROCESSED' " + \
				"order by bpq.CREATE_DATE "	
			String theDateNowStr = Date.DatetoString(theDateNow,'%d.%m.%Y') 
			TableSelectA = str.format( TableSelectA, theDateNowStr )
			Dynamic resultTSA = capi.exec(dbconnect.fconnection, TableSelectA )
			if isError (resultTSA)
				.fError = Error.ErrorToString(resultTSA)
			return Undefined
			end
			
			.DataA = resultTSA
		
			/*=== Select Tab B ===*/
			
			if isFeature(request, "sFrDt") && isDefined(request.sFrDt) && \
				isFeature(request, "sToDt") && isDefined(request.sToDt)
				
				String FromDate = request.sFrDt
				String ToDate = request.sToDt
				.dtpckFrDt = request.sFrDt
				.dtpckToDt = request.sToDt
						
						
				Dynamic StTrzn2 = capi.StartTransaction (dbconnect.fconnection) // Start Transaction 2
				if isError(StTrzn2)
					.fError = Error.ErrorToString(StTrzn2) // test Start Transaction 2
					return Undefined
				end
						
				String	TableSelectB =	"select " + \ 
					"bpq.PACKAGE_ID, " + \
					"bpq.USERID, " + \
					"bpq.USERNAME, " + \
					"bpq.CREATE_DATE as CR_DT, " + \
					"bpq.START_DATE as ST_DT, " + \
					"bpq.END_DATE as END_DT, " + \
					"bpq.STATUS, " + \
					"bpq.DOCUMENT_COUNT as DOC_CNT, " + \
					"bpq.SET_COUNT as SET_CNT, " + \
					"dt.Name as PKG_NAME " + \
					"from EDPM_BULKPKGS_QUEUE bpq " + \
					"inner join DTree dt on dt.DataID = bpq.PACKAGE_ID " + \
					"where bpq.STATUS='PROCESSED' and (bpq.END_DATE between CONVERT(DATETIME, :p1, 104) and CONVERT(DATETIME, :p2, 104)+1) " + \
					"order by bpq.END_DATE desc "
					
				Dynamic	resultTSB = capi.exec(dbconnect.fconnection, TableSelectB, FromDate, ToDate )
				if isError (resultTSB)
					.fError = Error.ErrorToString(resultTSB)
					capi.EndTransaction (dbconnect.fconnection, capi.rollback)// rollback Transaction 2
				return Undefined
				end
				
				capi.EndTransaction (dbconnect.fconnection, capi.commit) // commit Transaction 2
				
				.DataB = resultTSB
				
			else
				
				Date DtFlt1 = Date.Now()
				Date DtFlt2 = Date.Now()
				String StDtFlt1 = Date.DatetoString(DtFlt1, '%d.%m.%Y')
				String StDtFlt2 = Date.DatetoString(DtFlt2, '%d.%m.%Y')
				.FilterFromDate = DtFlt1
				.FilterToDate = DtFlt2
				
				String FromDate = StDtFlt1
				String ToDate = StDtFlt2
				
				Dynamic StTrzn2 = capi.StartTransaction (dbconnect.fconnection) // Start Transaction 2
				if isError(StTrzn2)
					.fError = Error.ErrorToString(StTrzn2) // test Start Transaction 2
					return Undefined
				end
				
				String TableSelectB = "select " + \ 
					"bpq.PACKAGE_ID, " + \
					"bpq.USERID, " + \
					"bpq.USERNAME, " + \
					"bpq.CREATE_DATE as CR_DT, " + \
					"bpq.START_DATE as ST_DT, " + \
					"bpq.END_DATE as END_DT, " + \
					"bpq.DOCUMENT_COUNT as DOC_CNT, " + \
					"bpq.SET_COUNT as SET_CNT, " + \
					"bpq.STATUS, " + \
					"dt.Name as PKG_NAME " + \
					"from EDPM_BULKPKGS_QUEUE bpq " + \
					"inner join DTree dt on dt.DataID = bpq.PACKAGE_ID " + \
					"where bpq.STATUS='PROCESSED' and (bpq.END_DATE between CONVERT(DATETIME, :p1, 104) and CONVERT(DATETIME, :p2, 104)+1) " + \
					"order by bpq.END_DATE desc "
					
				Dynamic	resultTSB = capi.exec(dbconnect.fconnection, TableSelectB, FromDate, ToDate )
				if isError (resultTSB)
					.fError = Error.ErrorToString(resultTSB)
					capi.EndTransaction (dbconnect.fconnection, capi.rollback)// rollback Transaction 2
				return Undefined
				end
				
				capi.EndTransaction (dbconnect.fconnection, capi.commit) // commit Transaction 2
				
				.DataB = resultTSB
				
			end // isFuture for FrDt ToDt in Table B
			
			return Undefined 
		end
		
		function start( object prgCtx, object dbconnect, integer pkgn, record request )
			dynamic StTrzn = capi.StartTransaction (dbconnect.fconnection) // Start Transaction
			if isError(StTrzn)
				.fError = Error.ErrorToString(StTrzn) // test Start Transaction
				return Undefined
			end
			
			String TableAStartPkg = 	"update EDPM_BULKPKGS_QUEUE set " + \
			 	"STATUS = 'WAITING' " + \
			 	"where PACKAGE_ID = :param "
			
			Dynamic	resTableAStartPkg = capi.exec(dbconnect.fconnection, TableAStartPkg, pkgn)
				
			if isError (resTableAStartPkg)
				.fError = Error.ErrorToString(resTableAStartPkg)
				capi.EndTransaction (dbconnect.fconnection, capi.rollback) // rollback Transaction
				return Undefined
			end
			
			Dynamic StartSts = $LLIAPI.AuditSubsystem.Audit(
				$AuditBulkUploadQueue, \			// auditID
				prgCtx, \				// prgCtx
				pkgn, \					// dataID
				$TypeFolder, \			// subType
				prgCtx.USession().fUserId, \			// userID
				"Resume Package in Queue", \				// value1
				Undefined, \				// value2
				Undefined, \			// valueKey
				Undefined, \			// when
				Undefined, \			// extraAuditInfo
				Undefined, \			// systemInfo
				undefined )			// languageCode
			if(!StartSts.ok)
				.fError = StartSts.ErrMsg
				capi.EndTransaction (dbconnect.fconnection, capi.rollback)
				return Undefined
			end	
			
			capi.EndTransaction (dbconnect.fconnection, capi.commit) // commit Transaction
			.fLocation=Str.format("%1?func=kpodocex.BulkPkgsQueueViewer",request.script_name)
		end
		
		function stop( object prgCtx, object dbconnect, integer pkgn, record request )
			dynamic StTrzn = capi.StartTransaction (dbconnect.fconnection) // Start Transaction
			if isError(StTrzn)
				.fError = Error.ErrorToString(StTrzn) // test Start Transaction
				return Undefined
			end
			
			String TableAStopPkg = 	"update EDPM_BULKPKGS_QUEUE set " + \
			 	"STATUS = 'STOPPED' " + \
			 	"where PACKAGE_ID = :param"
			
			Dynamic	resTableAStopPkg = capi.exec(dbconnect.fconnection, TableAStopPkg, pkgn)
				
			if isError (resTableAStopPkg)
				.fError = Error.ErrorToString(resTableAStopPkg)
				capi.EndTransaction (dbconnect.fconnection, capi.rollback) // rollback Transaction
				return Undefined
			end
			
			Dynamic StopSts = $LLIAPI.AuditSubsystem.Audit(
				$AuditBulkUploadQueue, \			// auditID
				prgCtx, \				// prgCtx
				pkgn, \					// dataID
				$TypeFolder, \			// subType
				prgCtx.USession().fUserId, \			// userID
				"Stop Package in Queue", \				// value1
				Undefined, \				// value2
				Undefined, \			// valueKey
				Undefined, \			// when
				Undefined, \			// extraAuditInfo
				Undefined, \			// systemInfo
				undefined )			// languageCode
			if(!StopSts.ok)
				.fError = StopSts.ErrMsg
				capi.EndTransaction (dbconnect.fconnection, capi.rollback)
				return Undefined
			end	
			
			capi.EndTransaction (dbconnect.fconnection, capi.commit) // commit Transaction
			.fLocation=Str.format("%1?func=kpodocex.BulkPkgsQueueViewer",request.script_name)
		end
		
		function restart( object prgCtx, object dbconnect, integer pkgn, record request )
			dynamic StTrzn = capi.StartTransaction (dbconnect.fconnection) // Start Transaction
			if isError(StTrzn)
				.fError = Error.ErrorToString(StTrzn) // test Start Transaction
				return Undefined
			end
			
			String TableARestPkg = 	"update EDPM_BULKPKGS_QUEUE set " + \
			 	"START_DATE = null, " + \
			 	"END_DATE = null, " + \
			 	"STATUS = 'WAITING', " + \
			 	"CREATE_DATE = CONVERT(DATETIME, :param1, 104)  " + \
			 	"where PACKAGE_ID = :param2 "
			
			Dynamic	resTableARestPkg = capi.exec(dbconnect.fconnection, TableARestPkg, Date.DatetoString(Date.Now(),'%d.%m.%Y %H:%M:%S'), pkgn)
				
			if isError (resTableARestPkg)
				.fError = Error.ErrorToString(resTableARestPkg)
				capi.EndTransaction (dbconnect.fconnection, capi.rollback) // rollback Transaction
				return Undefined
			end
			
			Dynamic RestartSts = $LLIAPI.AuditSubsystem.Audit(
				$AuditBulkUploadQueue, \			// auditID
				prgCtx, \				// prgCtx
				pkgn, \					// dataID
				$TypeFolder, \			// subType
				prgCtx.USession().fUserId, \			// userID
				"Restart Package in Queue", \				// value1
				Undefined, \				// value2
				Undefined, \			// valueKey
				Undefined, \			// when
				Undefined, \			// extraAuditInfo
				Undefined, \			// systemInfo
				undefined )			// languageCode
			if(!RestartSts.ok)
				.fError = RestartSts.ErrMsg
				capi.EndTransaction (dbconnect.fconnection, capi.rollback)
				return Undefined
			end	
			
			capi.EndTransaction (dbconnect.fconnection, capi.commit) // commit Transaction
			.fLocation=Str.format("%1?func=kpodocex.BulkPkgsQueueViewer",request.script_name)
		end
		
		function deleteOfQueue( object prgCtx, object dbconnect, integer pkgn, record request )
			dynamic StTrzn = capi.StartTransaction (dbconnect.fconnection) // Start Transaction
			if isError(StTrzn)
				.fError = Error.ErrorToString(StTrzn) // test Start Transaction
				return Undefined
			end
			
			String TableADelPkg = "delete from EDPM_BULKPKGS_QUEUE " + \
				"where PACKAGE_ID = :param1 "
			
			Dynamic	resTableADelPkg = capi.exec(dbconnect.fconnection, TableADelPkg, pkgn)
		
			if isError (resTableADelPkg)
				.fError = Error.ErrorToString(resTableADelPkg)
				capi.EndTransaction (dbconnect.fconnection, capi.rollback) // rollback Transaction
				return Undefined
			end
			
			Dynamic RemoveSts = $LLIAPI.AuditSubsystem.Audit( // loging Remove PKGS (properties of pkg->audit)
				$AuditBulkUploadQueue, \			// auditID
				prgCtx, \				// prgCtx
				pkgn, \					// dataID
				$TypeFolder, \			// subType
				prgCtx.USession().fUserId, \			// userID
				"Remove Package from Queue", \				// value1
				Undefined, \				// value2
				Undefined, \			// valueKey
				Undefined, \			// when
				Undefined, \			// extraAuditInfo
				Undefined, \			// systemInfo
				undefined )			// languageCode
			if(!RemoveSts.ok)
				.fError = RemoveSts.ErrMsg
				capi.EndTransaction (dbconnect.fconnection, capi.rollback)
				return Undefined
			end
			capi.EndTransaction (dbconnect.fconnection, capi.commit) // commit Transaction
			.fLocation=Str.format("%1?func=kpodocex.BulkPkgsQueueViewer",request.script_name)
		end
	endscript
	
	override function SubclassExecuteComponents()
		
		Object		pageManager 
		Object 		guiComponents
		Object		title
		    
		//Record		request = .fArgs
		//Object		prgCtx = request.prgCtx
		
		Object		sbrokerModule = .Module()
		String		sbrokerHTMLPrefix = sbrokerModule.HTMLPrefix()
		
		guiComponents = .fGUIComponents
		pageManager = .GetPageManager()
		
		title = guiComponents.title
		title.SetTitle1( [KPODOCEXTENSION.BULK_PACKAGES_QUEUE] )
		title.SetBGImage( .ModImg( "webdoc","customview-pictogram.gif" ) )
		title.SetPictogram( .ModImg( "webdoc","customview-pictogram.gif" ) )
		title.SetPictogramAlt( ' ' )
		
		guiComponents.livelink.SetContentHTMLFile( sbrokerHTMLPrefix, .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [KPODOCEXTENSION.BULK_PACKAGES_QUEUE] )
		pageManager.SetOnLoadScript( "" )
		guicomponents.footer.setisenabled(false)
	end
	
end
