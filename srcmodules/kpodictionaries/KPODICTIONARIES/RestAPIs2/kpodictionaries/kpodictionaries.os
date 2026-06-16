package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object kpodictionaries inherits RESTIMPL::RestAPIs2
	override string fResource = 'kpodictionaries'
	override boolean fEnabled = true
	
	function void result(objRef self, string apiError, assoc res)
		
		if (res.ok)
			self.fResult = res
			self.fStatusCode = 200
		else
			self.SetError(res.errMsg, Undefined, 400, apiError)
			self.fStatusCode = 400
		end
	end
	
	function void WebFileBytes( Dynamic ctxOut, String fileName, String mineType, string downloadName = "file" )
		
		File fr = File.Open(fileName, File.ReadBinMode)
		Web.Write(ctxOut, "Pragma: no-cache" + Web.CRLF)
		Web.Write(ctxOut, "Cache-Control: no-cache" + Web.CRLF)
		Web.Write(ctxOut, "Access-Control-Allow-Origin : *" + Web.CRLF)
		Web.Write(ctxOut, Str.Format("Content-Length: %1", fr.pSize) + Web.CRLF)
		Web.Write(ctxOut, Str.Format("Content-Disposition: attachment; filename=%1", downloadName) + Web.CRLF)
		Web.Write(ctxOut, Str.Format("Content-Type: %1", "application/octet-stream") + Web.CRLF)
		Web.Write(ctxOut, "Status: 200" + Web.CRLF)
		Web.Write(ctxOut, "Status-Code: 200" + Web.CRLF)
		Web.Write(ctxOut, Web.CRLF)
		Bytes b = File.ReadBytes(fr, 32000)
		while (!isError(b))
			
			Web.Write(ctxOut, b)
			b = File.ReadBytes(fr, 32000)
		end
		Socket.Close(ctxOut)
		File.Close(fr)
		File.Delete(fr)
	end
end