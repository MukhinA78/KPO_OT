package KPOWFEXTENTION::RequestHandlers

public object RequestHandler inherits WEBLL::LLRequestHandler

	override	Boolean	fEnabled = FALSE
	override	String	fFuncPrefix = 'kpowfextention'
	override	String	fHTMLLetter
	public		Dynamic	fRequest
	public		Dynamic	fResponse
	
	script CheckError
		function Boolean CheckError( \
				Dynamic	data, \					//	Data to validate.
				String	errMsg = Undefined )	//	End-user error message.
				
			Assoc	result
			
			Object	dbConnect = .PrgSession().fDBConnect
			Boolean	ok = TRUE
			
			
			//	Check data for an error.
			result = dbConnect.CheckError( data )
			
			//	Is data an Error?
			if ( !result.ok )
				
				ok = FALSE
				
				SetError( errMsg, \
						  data, \
						  result.errorList )
				
			//	Is data an error Assoc?
			elseif ( Type( data ) == Assoc.AssocType && \
					 data.ok == FALSE && \
					 ( Assoc.IsKey( data, "errMsg" ) || \
					   Assoc.IsKey( data, "apiError" ) ) )
				
				ok = FALSE
				
				//	Check error.
				result = dbConnect.CheckError( data.apiError )
				
				errMsg = ( IsDefined( errMsg ) ) ? errMsg : data.errMsg
				
				//	Is apiError an Error?
				if ( !result.ok )
					
					SetError( errMsg, \
							  data.apiError, \
							  result.errorList )
				else
					.fError = errMsg
				end
			end
			
			return ok
		end
		
		function void SetError( \
			String	errMsg, \
			Dynamic	apiError, \
			List	errorList )
			
			//	Set .fError.
			.fError = ( Type( errMsg ) == StringType ) ? errMsg : Str.String( apiError )
			
			//	Do we have an error list?
			if ( Length( errorList ) > 0 )
				
				String	detail
				Assoc	element
				Integer	i
				
				//	Set .fErrorDetail.
				detail = [WebLL_ErrMsg.ErrorStack] + Str.LF
				
				for ( i = 1; i <= Length( errorList ); i += 1 )
					
					element = errorList[i]
					detail += Str.Format( "----> %1)  %2:%3:%4%5", \
										  i, \
										  Str.ValueToString( element.error ), \
										  element.errMsg, \
										  element.detail, \
										  Str.LF )
				end
				
				.fErrorDetail = detail
				
			end
		end
	endscript
end
