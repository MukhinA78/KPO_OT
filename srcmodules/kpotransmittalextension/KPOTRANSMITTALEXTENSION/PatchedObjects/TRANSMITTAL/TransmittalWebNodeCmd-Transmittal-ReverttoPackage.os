package KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL

public object #'TransmittalWebNodeCmd-Transmittal-ReverttoPackage'# inherits TRANSMITTAL::TransmittalWebNodeCmd::Transmittal::ReverttoPackage

	override	Boolean	fEnabled = FALSE
	
	override function Boolean _SubclassIsEnabled(\
				Object	prgCtx,\				//	Program session.
				Dynamic	node,\					//	WebNodes view row.
				Dynamic	parent = Undefined )	//	WebNodes view row.


		Dynamic	status, statuslist

		status = CAPI.Exec( 
			prgCtx.fDbConnect.fConnection, 
						"SELECT status, coversheet_id FROM trans_data WHERE trans_id=:A1", 
						node.DataID )

		if ( status[ 1 ].status == 5 || status[ 1 ].status == 2 || status[ 1 ].status == 4 || status[ 1 ].status == 8)

			return TRUE

		else

			return FALSE

		end

		return FALSE

	end

end

