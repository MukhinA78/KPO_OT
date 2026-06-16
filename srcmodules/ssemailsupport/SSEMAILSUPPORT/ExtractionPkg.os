package SSEMAILSUPPORT

public object ExtractionPkg inherits MULTIFILE::ExtractionPkg
	
	function Assoc ExtractFilesFromProvider2(
		Object 	prgCtx, \
		List 	nodeIDs, \
		String	module,\
		String	outputPath = undefined, \
		Object	auditObj = undefined, \
		String	vernum = undefined,\
		Integer	maxDepth = 1, \
		Integer	currentDepth = 0)
		
		Assoc			retval, result, permCheck, input
		DAPISession		dSession = prgCtx.DSession().fSession
		DAPINODE 		node
		Integer			nodeID
		DAPIVersion 	version
		String			fileName
		List 			validSubtypes
				
		retval.ok = TRUE
		retval.errMsg = ""
		retval.fFileSize = 0
		retval.fFileCount = 0
		retval.fVersionInfo = Assoc.CreateAssoc()
	
		result = $MULTIFILE.Utils.GetValidSubTypes( prgCtx, module )
		
		if result.ok
			
			validSubtypes = result.ValidSubTypes
			// loop through a list of items, processing document objects and recursing through container objects
			for nodeID in nodeIDs
				// get the node
				result = ._GetNodeFromID( prgCtx, nodeID )
				if result.ok
					node = result.node
				else
					retval.ok = FALSE
					retval.errMsg = result.errMsg
					return retval
				end
				
				// only process object types that are supported		
				if node.pSubType in validSubtypes && node.pSubType == 144
					
					// strip invalid characters from the object name
					fileName = .StripFileName( node.pName )
					
					permCheck = .CheckMultiPerms ( node )
					
		 			if (permCheck.ok)
						// Construct Input
						input.currentDepth = currentDepth
						input.maxDepth = maxDepth
						input.outputPath = outputPath
						input.fileName = fileName
						input.node = node
						input.dSession = dSession
						input.version = version
						input.module = module
						input.auditObj = auditObj
						
						result = .PerformFetch( input,  prgCtx )
						
						if result.ok
							
							if IsDefined(result.fFileCount)
								retval.fFileCount += result.fFileCount
							end
							
							if IsDefined(result.fFileSize)
								retval.fFileSize += result.fFileSize
							end
							
							if IsDefined(result.fVersionInfo )
								retval.fVersionInfo = Assoc.Merge( retval.fVersionInfo, result.fVersionInfo )
							end 
							
						else
							if ( currentDepth != maxDepth )
								retval.ok = FALSE
								retval.errMsg = result.errMsg
							else
								//Cycle Through Children
							end
						end
						
					end
				else
					//Cycle through other nodes for successes
					
				end
			end
		else
			retval.ok = false
			retval.errMsg = result.errMsg
		end
		
		return retval
	end
end