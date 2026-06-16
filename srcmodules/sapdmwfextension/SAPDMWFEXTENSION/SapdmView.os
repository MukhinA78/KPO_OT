package SAPDMWFEXTENSION

public object SapdmView inherits WEBWFP::WFPackage

	override	Integer	fSubType = 1
	override	Integer	fType = 1015


	// Return information about a single data type, to be used by the 
	// HTML-based map painter.
	
	override function Assoc GetMapData( \
		Object		prgCtx, \
		Dynamic		context, \
		Dynamic		data )
		
		Dynamic		retVal
		
		retVal = Assoc.CreateAssoc()
		retVal.HTMLFile = 't_sapdmview.html'
		retVal.ModuleName = 'sapdmwfextension'
		
		retVal.Data = Assoc.CreateAssoc()		
		retVal.Data.taskInfo = context
		
		$Sapdmwfextension.SapdmViewUtils.GetData(retVal.Data, context.FORM)
		
		return( retVal )
	end
	
	
	

	// Save information about a single data type, to be used by the 
	// HTML-based map painter. (per task - uninitiated WF step's package
	// specific stuff)
	
	override function Assoc PutMapData( \
		Object		prgCtx, \
		Dynamic		context, \
		Dynamic		data, \
		Record		r )
	
		Assoc		retVal
	
		retVal.OK = TRUE
	
		if IsUndefined( context.Form )
			context.Form = Assoc.CreateAssoc()
		end
		
		$Sapdmwfextension.SapdmViewUtils.PutData(r, context.FORM)
		
		return retVal
	end

end
