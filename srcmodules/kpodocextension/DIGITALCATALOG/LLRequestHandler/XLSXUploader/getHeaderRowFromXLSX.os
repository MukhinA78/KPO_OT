package DIGITALCATALOG::LLRequestHandler::XLSXUploader

public Object getHeaderRowFromXLSX inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override	Boolean	fEnabled = true
	override function Dynamic Execute(\
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		r )
		
		object		prgCtx = .PrgSession()
		dynamic		cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		dynamic		xs = $DIGITALCATALOG.XLSXUtils.getXLSXUploaderSettings( prgCtx )
		Assoc fileInfo = Assoc{	'file' : r.file,\
								'file_content_type' : r.file_content_type, \
								'file_filelength' : r.file_filelength, \
								'file_filename' : r.file_filename }
								
		assoc authData = $DIGITALCATALOG.HarvesterUtils.getAuthToken( prgCtx, cs.DocHarvesterUserID, cs.DocHarvesterUserSecret )
		assoc rowData = $DIGITALCATALOG.HarvesterUtils.getHeaderRowFromXLSX( prgCtx, authData.data.Authorization, fileInfo, cs, xs )
		if( rowData.ok )
			return .ok( ctxOut, rowData.data )
		else
			return .err( ctxOut, rowData.errMsg )
		end
	end
end
