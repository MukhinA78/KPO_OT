package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object exportDictionaryToFile inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {{'DictID', IntegerType, 'DictID', false}}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object prgCtx = .PrgSession()
		assoc res = $KPODICTIONARIES.Utils.exportDictionaryToFile(prgCtx, r.DictID)
		if (!res.ok)
			
			.err(ctxOut, res.errMsg)
		end
		
		.WebFileBytes(ctxOut, res.data.filePath, "application/octet-stream", res.data.newFileName)
		File.Delete(res.data.filePath)
		
		return undefined
	end
	
	function void WebFileBytes(Dynamic ctxOut, String fileName, String mineType, string downloadName = "file")
		
		File f = File.Open(fileName, File.ReadBinMode)
		if (!IsError(f))
			
			Assoc	stt = File.Stat(f)
			Integer fileSize = stt.st_size
			Bytes	b = File.ReadBytes(f, fileSize)
			File.Close(f)
			
			String	cl = Str.Format("Content-Length: %1%2", fileSize, Web.CRLF)
			
			Web.Write(ctxout, str.format("Content-Type: %1", mineType) + Web.CRLF)
			Web.Write(ctxout, str.format("Content-Disposition: attachment; filename=%1", downloadName) + Web.CRLF)
			Web.Write(ctxout, cl)
			Web.Write(ctxout, Web.CRLF)
			Web.Write(ctxout, b)
		end
	end
end