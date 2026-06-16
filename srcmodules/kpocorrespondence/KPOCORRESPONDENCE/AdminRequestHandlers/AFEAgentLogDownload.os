package KPOCORRESPONDENCE::AdminRequestHandlers

public object AFEAgentLogDownload inherits KPOCORRESPONDENCE::#'KPOCORRESPONDENCE AdminRequestHandler'#

	override	Boolean	fEnabled = TRUE
	/*
		* This is the method subclasses implement to provide their functionality.
		*
		* @param {Dynamic} ctxIn
		* @param {Dynamic} ctxOut
		* @param {Record} request
		*
		* @return {Dynamic} Undefined
		*/
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		File		reportFile
		Integer		chunkSize
		String		header
		String		reportFilePath
		String		strData
		
		reportFilePath = "C:\OPENTEXT\logs\afeagent.txt"
		
		
		if IsUndefined( reportFilePath ) || !File.Exists( reportFilePath )
			.fError = [KPOCORRESPONDENCE_ERRORS.ThereIsNoAfeLog]
		else
			reportFile = File.Open( reportFilePath, File.ReadMode )
			if IsError( reportFile )	
				.fError = [KPOCORRESPONDENCE_ERRORS.ErrorOpeningAfeLogFileToDownload]
				return Undefined
			end
			
			//	Setup headers to prompt for save/open.	
			header = Str.Format( "Content-Type: %2%1Content-Length: %3%1", Web.CRLF, "application/octet-stream", reportFile.pSize )		
			header += Str.Format( 'Content-Disposition: attachment; filename=%1', File.GetName( reportFile ) ) + Web.CRLF + Web.CRLF
			Web.Write( ctxOut, header )
			
			//	12000 is an arbitrary chunk number used in this case.
			chunkSize = 12000
					
			for ( strData = File.Read( reportFile , chunkSize ); strData != File.E_Eof; strData = File.Read( reportFile, chunkSize ) )	
				Web.Write( ctxOut, strData + Web.CRLF )
		    end
			
			File.Close( reportFile )
			Socket.Close( ctxOut )
			.fSocketClosed = TRUE
		end
		
		return Undefined
	end
end
