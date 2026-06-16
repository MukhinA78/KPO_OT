package KPOEDPM::LLRequestHandlers::SQ

public Object addVersion inherits KPOEDPM::LLRequestHandlers::LLRequestHandler

	override	List	fPrototype = {\
								{ "docAddVerID", IntegerType, "docAddVerID", TRUE, undefined },
								{ "file", StringType, "file", TRUE, undefined },
								{ "file_filename", StringType, "file_filename", TRUE, undefined },
								{ "file_filelength", StringType, "file_filelength", TRUE, undefined },
								{ "file_content_type", StringType, "file_content_type", TRUE, undefined }
	}

	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Object		prgCtx = .PrgSession()
		Assoc 		ret
		Integer		nodeID
		Assoc		fileInfo
		
		if isFeature( request, "docAddVerID" ) && isDefined( request.docAddVerID )
			nodeID = request.docAddVerID
			if isFeature( request, "file" ) && isDefined( request.file ) && isFeature( request, "file_filename" ) && isDefined( request.file_filename )
				fileInfo = Assoc{
						"file": request.file,
						"file_filename": request.file_filename,
						"file_filelength": request.file_filelength,
						"file_content_type": request.file_content_type
				}			
				ret = $KPOEDPM.SQUtils.addRevisionDocVersion( prgCtx, nodeID, fileInfo )
			else
				ret = Assoc{ "ok": false, "errMsg": "File info is undefined." }
			end
			
		else
			ret = Assoc{ "ok": false, "errMsg": "Node ID is undefined." }
		end

		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )

	end

end
