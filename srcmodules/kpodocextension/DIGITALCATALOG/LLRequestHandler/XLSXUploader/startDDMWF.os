package DIGITALCATALOG::LLRequestHandler::XLSXUploader

public Object startDDMWF inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "DDMID", IntegerType, "DDMID", false }, \
				{ "ctrlWfName", StringType, "ctrlWfName", false } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object		prgCtx = .PrgSession()
		dynamic		xs = $DIGITALCATALOG.XLSXUtils.getXLSXUploaderSettings( prgCtx )
		
		//list disciplines = Web.FromJSON( r.disciplines )
		String	_guid = Str.Format( "%1", prgCtx.fDbConnect.GenerateGUID() )
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction( con )
		
		assoc res = $DIGITALCATALOG.DDMWFUtils.InitiateWF( \
			prgCtx, \
			xs.DDMFillingControllerWFMapID,
			str.format( "DDM_Ctrl_Filling_%1_%2", r.ctrlWfName, _guid ), \
			undefined, \
			r.disciplines, \ 
			r.DDMID )
		if( !res.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			return .ok( ctxOut, res.data )
		end
		
		integer ctrlSubWorkID, ctrlSubTaskID, ctrlStatusID, ctrlWorkID = res.data
		
		string sqlStr = "select SubWorkTask_WorkID WorkID, SubWorkTask_SubWorkID SubWorkID, SubWorkTask_TaskID TaskID, SubWorkTask_Status StatusID from WSubWorkTask where SubWorkTask_WorkID = %1 and SubWorkTask_PerformerID is not null"
		sqlStr = str.format( sqlStr, ctrlWorkID )
		res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		
		if( !res.ok )
			
			return .err( ctxOut, res.errMsg )
		end
		
		ctrlSubWorkID = res.data[ 1 ].SubWorkID
		ctrlSubTaskID = res.data[ 1 ].TaskID
		ctrlStatusID = res.data[ 1 ].StatusID
		
		sqlStr = "insert into KPO_DDM_WWork_Extension( CtrlWorkID, CtrlSubWorkID, CtrlTaskID, StatusID, DisciplinesIDS, DDMID ) values( %1, %2, %3, %4, N'%5', %6 )"
		sqlStr = str.format( sqlStr, ctrlWorkID, ctrlSubWorkID, ctrlSubTaskID, ctrlStatusID, r.disciplines, r.DDMID )
		
		res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok )
			CAPI.EndTransaction( con, CAPI.COMMIT )
			return .ok( ctxOut, assoc{ "workID" : ctrlSubWorkID, "subWorkID" : ctrlSubTaskID, "taskID" : ctrlSubTaskID } )
		else
		 	CAPI.EndTransaction( con, CAPI.rollback )
			return .err( ctxOut, res.errMsg )
		end
	end
end
