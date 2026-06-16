package KPOEDPM::LLRequestHandlers::SQ

public Object addDocument inherits KPOEDPM::LLRequestHandlers::LLRequestHandler
	
	

	override	List	fPrototype = {\
								{ "compID", IntegerType, "compID", TRUE, undefined },
								{ "isMaster", BooleanType, "isMaster", TRUE, false },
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
		Integer		parentID
		Assoc		fileInfo
		Boolean		isMaster = false
		
		if isFeature( request, "compID" ) && isDefined( request.compID )
			parentID = request.compID
			if isFeature( request, "file" ) && isDefined( request.file ) && isFeature( request, "file_filename" ) && isDefined( request.file_filename )
				fileInfo = Assoc{
						"file": request.file,
						"file_filename": request.file_filename,
						"file_filelength": request.file_filelength,
						"file_content_type": request.file_content_type
				}
				
				if isFeature( request, "isMaster" ) && isDefined( request.isMaster )
					isMaster = request.isMaster
				end
				ret = $KPOEDPM.SQUtils.addRevisionDocument( prgCtx, parentID, fileInfo, isMaster )
			else
				ret = Assoc{ "ok": false, "errMsg": "File info is undefined." }
			end
			
		else
			ret = Assoc{ "ok": false, "errMsg": "Parent Node ID is undefined." }
		end

		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )

	end

end
