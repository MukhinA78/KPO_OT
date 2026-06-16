package PAWDPATCHES::PatchedObjects::WEBSBROKER

public Object BrokerUtil inherits WEBSBROKER::BrokerUtil

	/**
	 * Return the List of selectable location subtypes for the Location (Browse Livelink) search component.
	 *
	 * Omit subtypes which are marked as non-browseable volumes.
	 *
	 * @param {Object} prgCtx 
	 *
	 * @return {List} 
	 */
	override function List GetBrowseLivelinkLocations(\
		Object		prgCtx )

		Object  cbObject
		Dynamic cbLocationEntry
		List    locations


		// Use the cached data, if its available.

		if ( IsDefined( .fBrowseLivelinkLocations ) )

			locations = .fBrowseLivelinkLocations

		else

			// Iterate over all LLNodes types and add all containers to the list.
			// Omit subtypes that are not browsseable volumes.

			for cbObject in $LLIAPI.LLNodeSubsystem.GetItems()

				if ( cbObject.fContainer == TRUE )

					if ( ( cbObject.fIsVolume ) && ( cbObject.fBrowseableVolume == 0 ) )

						continue

					end

					locations = List.SetAdd( locations, cbObject.fSubType )

				end

			end

			// Iterate over the BrowseLivelinkSubsystem.

			for cbObject in $WebSBroker.BrowseLivelinkSubsystem.GetItems()

				for cbLocationEntry in cbObject.GetLocations( prgCtx )

					if ( IsDefined( cbLocationEntry ) )

						locations = List.SetAdd( locations, cbLocationEntry )

					end

				end

			end

			// Write locations to cache.

			.fBrowseLivelinkLocations = locations

		end
		// OVERRIDE START
		List updatedLocations = {}
		integer loc
		for loc in locations
			if (loc != 203 && loc != 143 && loc != 3030329 && loc != 3030330 && loc != 3030331 && loc != 3030333 && loc != 3030334 && loc != 3030335 && loc != 3030338 && loc != 3030339 && loc != 3030343 && loc != 3030371 && loc != 3030372 && loc != 3030756 && loc != 3030780)
				updatedLocations = {@updatedLocations, loc}
			end
		end
		return updatedLocations
		// OVERRIDE end
		// BEFORE OVERRIDE - return locations
	end

end
