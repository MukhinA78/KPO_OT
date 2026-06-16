package KPOWFEXTENTION::Utils

public object NotifyUtils inherits KPOWFEXTENTION::root
	
	public function String CreateParametersString ( Assoc ascParams )
		
		String	strParams, key
		List	keys = Assoc.Keys( ascParams )
		
		strParams = '<rows>'
		
		for key in keys
			if IsDefined( ascParams.( key ) )
				strParams+= Str.Format('<row name="%1">%2</row>', key, ascParams.( key ) )
			else
				strParams+= Str.Format('<row name="%1"></row>', key )
			end
		end 
		
		strParams+= '</rows>'
		
		return strParams
		
	end
	
	public function Assoc InsertRecordToNotifyTable ( \
								Object		prgCtx, \
								Integer		typeID, \
								String		params	=	'', \
								Integer		unitID	=	-1, \
								Integer		authorID =	-1 )
								
		String			stmSQL
		Dynamic			dbResult
		Object			dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT		LLConnect	=	dbConnect.fConnection
		Assoc			retVal		=	Assoc.CreateAssoc()
			
		retVal.OK	=	TRUE
		retVal.ErrMsg =	''
		
		stmSQL = 'INSERT INTO SAPDM_NTFC_QUEUE (NTFC_TYPE_ID, UNIT_ID, AUTHOR_ID, PARAMETERS, STATUS) VALUES (:A1, :A2, :A3, :A4, :A5)'
		
		if ( dbConnect.StartTrans() )
			
			dbResult = CAPI.Exec( LLConnect, stmSQL, typeID, unitID, authorID, params, 'Active' )
			
			if IsError( dbResult )
				retVal.OK = FALSE
				retVal.ErrMsg = 'Error during execute SQL-statement'
			end
			
			dbConnect.EndTrans( IsNotError( dbResult ) )
		else
			
			retVal.OK = FALSE
			retVal.ErrMsg = 'Error during start of the transaction'
		end
		
		return retVal
	end
end
