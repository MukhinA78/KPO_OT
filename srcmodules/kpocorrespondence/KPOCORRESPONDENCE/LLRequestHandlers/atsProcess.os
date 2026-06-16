package KPOCORRESPONDENCE::LLRequestHandlers

public object ATSProcess inherits KPOCORRESPONDENCE::#'KPOCORRESPONDENCE LLRequestHandler'#

	override	Dynamic	fLocation = ''
	override	Dynamic	fPrototype = \
				{\
					{ "nodeId", IntegerType, "Node ID", FALSE }\
				}
				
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
			
			Assoc		ret
			Integer 	nodeID
			String		queryString
			
			
			nodeID = .fArgs.nodeId
			
			// Check if node is still indexing
			ret = $KPOCORRESPONDENCE.Utils.IsNodeIndexing (.PrgSession(), nodeID)
			if ret.ok
				
				if ret.value == FALSE				
					Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
					
					// Read settings
					Dynamic res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'CorrSettings' )
						
					if IsUndefined( res ) or IsError( res )
						.fError = [KPOCORRESPONDENCE_ERRORS.ReadSettingsError]			
					end			
					
					queryString = res.ATSHost
					Integer categoryID 	= res.categoryID
					Integer ATSProcessAttrID 	= res.ATSProcessAttrID
								
					// Read category "Correspondence Profile"
					res = $PAWDATTRIBUTES.Utils.getAttrValue (prgCtx, nodeID, categoryID, ATSProcessAttrID )
							
					if !(res.ok && Length(res.value) > 0 && res.value[1] != Undefined && res.value[1] != 0)
						.fLocation = queryString + "ProcessDetails.aspx?id=0&docnum=" + Str.String(nodeID) + "&system=1&verify=no"
					else
						.fLocation = queryString + "Processes.aspx?id=" + Str.String(res.value[1]) + "&mode=1"
					end
					
										
				else
					.fError = [KPOCORRESPONDENCE_ERRORS.NodeIsIndexing]
				end
			else
				.fError = ret.errMsg
			end
			
			return Undefined
		end

end
