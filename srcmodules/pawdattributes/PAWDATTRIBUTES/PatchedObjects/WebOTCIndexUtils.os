package PAWDATTRIBUTES::PatchedObjects

public object WebOTCIndexUtils inherits WEBOTCINDEX::WebOTCIndexUtils // PAWDATTRIBUTES::PatchedObjects::Patch
	/**
	 * Return the formatter object for this region name.
	 *
	 * Handlers for non attribute regions are determined in this order:
	 *
	 * 1) $WebOTCIndex.RegionFormatterSubsystem white lists
	 * 2) opentext.ini [RegionFormatters] region name entries
	 * 3) $WebOTCIndex.RegionFormatterSubsystem region name handlers
	 * 4) $WebOTCIndex.RegionFormatterSubsystem region type handlers (inferred by scanning region name for type substrings)
	 *
	 * fRegionDisplayMap contains cache of region name -> formatter object
	 *
	 * @param {Object} prgCtx 
	 * @param {String} regionName 
	 *
	 * @return {Object} 
	 */

	override script GetRegionFormatter
		function Object GetRegionFormatter( \
			Object		prgCtx, \
			String		regionName )
			
			Assoc 		checkVal
			Object		regionFormatter
			String		iniFormatter
			Assoc		catIDCache
			
			if ( IsUndefined( .fRegionDisplayMap ) )
				
				.fRegionDisplayMap = Assoc.CreateAssoc()
			end 
			// The caching here could be wrong in this unlikely scenario:
			// A category attribute fixed field was not marked as displayable when first encountered here.
			// It would be cached as associated with the default display object until the server restarted, 
			// even if the region were made displayable or requested by a user with Sys Admin rights.
			
			if ( ! Assoc.IsKey( .fRegionDisplayMap, regionName ) )
				
				catIDCache = prgCtx.GetProperty( 'catIdCache' )
				
				if ( IsUndefined( catIDCache ) )
				
					catIDCache = Assoc.CreateAssoc()
				end
				
				// We have a category attribute region, we need to get the type from the RDB.
				checkVal = $OTCIndexMain.Utils.IsAttributeRegion( prgCtx, regionName, catIDCache )
				
				// we got a valid attribute def'n.  set the attribute region
				if ( checkVal.ok )
				
					// Attribute types listed within LLAPI:Root:LLAttribute
					// Name			fType Value		Name			fType Value
					// boolean  	5				Integer			2
					// date			13, -7			Real 			-4
					// string 		-1				User			14
					// set			-18, ignored, the Set regions are not extracted.
					// CalendarAttribute 10058  
					
					switch checkVal.attrType
						case 13, -7, 10058
							
							.fRegionDisplayMap.( regionName ) = $WebOTCIndex.RegionFormatterSubsystem.GetItem( 'date' )
						end
						case 5 
							
							.fRegionDisplayMap.( regionName ) = $WebOTCIndex.RegionFormatterSubsystem.GetItem( 'boolean' )
						end
						case 14
							
							.fRegionDisplayMap.( regionName ) = $WebOTCIndex.RegionFormatterSubsystem.GetItem( 'user' )
						end
						case 2
							
							.fRegionDisplayMap.( regionName ) = $WebOTCIndex.RegionFormatterSubsystem.GetItem( 'integer' )
						end
						case -4
							
							.fRegionDisplayMap.( regionName ) = $WebOTCIndex.RegionFormatterSubsystem.GetItem( 'real' )
						end
						case 600
							
							.fRegionDisplayMap.( regionName ) = $WebOTCIndex.RegionFormatterSubsystem.GetItem( 'dictionary' )
						end
						default
							
							.fRegionDisplayMap.( regionName ) = $WebOTCIndex.RegionFormatterDefault
						end
					end
					
					if ( IsUndefined( .fRegionDisplayMap.( regionName ) ) )
						
						// Region is in the index but no longer in the attr object, use the default formatter.
						.fRegionDisplayMap.( regionName ) = $WebOTCIndex.RegionFormatterDefault
					end
					
				else
					
					// Check the region handler whitelists, starting with the default.
					for regionFormatter in { $WebOTCIndex.RegionFormatterDefault, @$WebOTCIndex.RegionFormatterSubsystem.GetItems() }
					
						if ( regionName in regionFormatter.fRegionWhitelist )
						
							.fRegionDisplayMap.( regionName ) = regionFormatter
							
							return regionFormatter
						end
					end
					
					// If there's a valid opentext.ini formatter for this region, use it.
					iniFormatter = $Kernel.SystemPreferences.GetPref( 'RegionFormatters', regionName )
					
					if ( IsDefined( iniFormatter ) )
						
						regionFormatter = $WebOTCIndex.RegionFormatterSubsystem.GetItem( iniFormatter )
						
						if ( IsDefined( regionFormatter ) )
							
							.fRegionDisplayMap.( regionName ) = regionFormatter
							return regionFormatter
						end
					end
					
					// Lookup from subsystem based on region name with fallback to default.
					// This will only work if region name is the same as .fType (name of data type).
					.fRegionDisplayMap.( regionName ) = $WebOTCIndex.RegionFormatterSubsystem.GetItem( regionName )	
					
					if ( .fRegionDisplayMap.( regionName ) == $WebOTCIndex.RegionFormatterDefault ) 
						
						// Region still has default handler - make one last attempt by scanning region name for a registered type
						for regionFormatter in $WebOTCIndex.RegionFormatterSubsystem.GetItems()
						
							if ( ( Length( regionFormatter.fType ) > 0 ) && IsDefined( Str.LocateI( regionName, regionFormatter.fType ) ) )
								
								// Update fRegionDisplayMap cache
								.fRegionDisplayMap.( regionName ) = regionFormatter
								
								break
							end
						end
					end
				end // if..else
			end
			
			return .fRegionDisplayMap.( regionName )
		end
	endscript
end
