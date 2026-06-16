package KPOBRAVAEXTENSION::PatchedObjects::BRAVA

public Object view inherits LLIAPI::AuditEvent::View

	

	/**
	 * Add audit record to database
	 *
	 * @param {Object} prgCtx               Either the program context or a DAPI context. Must be specified.
	 * @param {Date} when                   The timestamp of when the auditable event happened.
	 *
	 * @return {Assoc} 
	 * @returnFeature {Boolean} ok          FALSE if an error occurred; TRUE otherwise
	 * @returnFeature {String} errMsg       Error message if an error occurred
	 * @returnFeature {Dynamic} apiError    Error object if an error occurred
	 */
	override function Assoc _InsertAuditRecord( Object prgCtx, Date when )
		
		// PATCH start	
		$KPOBRAVAEXTENSION.Utils.updateBravaUsesInfo( prgCtx, prgCtx.fUserId )
		// PATCH end
		
		Assoc		retVal
		Dynamic		checkVal
		List		dbVersion
	
			
		if ( $AUDIT_VERSION == 1 )
				
			retVal = ._InsertAuditRecord_v1( prgCtx, when )
				
		elseif ( $AUDIT_VERSION == 2 )
			
			retVal = ._InsertAuditRecord_v2( prgCtx, when )
				
		elseif ( $AUDIT_VERSION == 3 )
			
			retVal = ._InsertAuditRecord_v3( prgCtx, when )
				
		else
				
			retVal = ._InsertAuditRecord_v4( prgCtx, when )
	
			//
			// If the audit fails, check the current audit version based on db version.
			// If the database hasn't been upgraded to v4 yet, determine the appropriate version and try again.
			//
			if ( retVal.ok != TRUE )
	
				checkVal = CAPI.Exec( prgCtx.fDbConnect.fConnection, "SELECT IniValue FROM KIni WHERE IniSection = :A1 AND IniKeyword = :A2", "Livelink.VersionInfo", "DatabaseVersion" ) 
					
				if ( IsNotError( checkVal ) && Length( checkVal ) == 1 )
						
					dbVersion = Str.StringToValue( checkVal[ 1 ].IniValue )
	
					if ( $DBWIZAPI.ExecPkg._NeedsUpgrade( { 6, 1, 11 }, dbVersion ) )
	
						retVal = ._InsertAuditRecord_v1( prgCtx, when )
	
						if ( retVal.ok == TRUE )
							$AUDIT_VERSION = 1
						end
	
					elseif ( $DBWIZAPI.ExecPkg._NeedsUpgrade( { 7, 1, 38 }, dbVersion ) )
	
						retVal = ._InsertAuditRecord_v2( prgCtx, when )
	
						if ( retVal.ok == TRUE )
							$AUDIT_VERSION = 2
						end
	
					elseif ( $DBWIZAPI.ExecPkg._NeedsUpgrade( { 8, 6, 0 }, dbVersion ) )
	
						retVal = ._InsertAuditRecord_v3( prgCtx, when )
	
						if ( retVal.ok == TRUE )
							$AUDIT_VERSION = 3
						end
						
					end
	
				else
					// don't log anything, as we want the original error to be returned
				end
	
			end
	
		end
			
		return retVal
			
	end

end
