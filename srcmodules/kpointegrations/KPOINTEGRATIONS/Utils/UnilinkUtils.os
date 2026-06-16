package KPOINTEGRATIONS::Utils

public object UnilinkUtils inherits KPOINTEGRATIONS::KPOINTEGRATIONSRoot
	// Function: GetPublishVersionID
	// Purpose:  Get publish version ID.
	// Parameters:  <prgCtx> - current program session; 
	//				<nodeid> - node identificator.	
	// Return: Assoc with fields: 
	//				<curVerID> - publish version ID. 
	// Remark: 
	//
	public function Integer GetPublishVersionID( Object prgCtx, Integer nodeid )
			
		Integer curVerID = -1;
		String	stmt = Str.Format("select [Ver] from PMEDOCS_UNILINK where DocID = %1", nodeid)
		Assoc dbResult = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt )
		if ( dbResult.ok ) && ( Length( dbResult.data ) > 0 )
		 		
		 	curVerID = dbResult.data[1].Ver
		end	
		return curVerID
	end
end