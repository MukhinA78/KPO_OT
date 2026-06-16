package KPOEDPM::LLRequestHandlers::SQ

public Object makeReleaseChangeable inherits KPOEDPM::LLRequestHandlers::LLRequestHandler
	
	override	List	fPrototype = {\
								{ "revID", IntegerType, "revID", TRUE, undefined }
	}

	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )

		Object		prgCtx = .PrgSession()
		Assoc		ret, catInfo
		Dynamic		key
		DAPINODE	node
		Integer		nodeID
		Object		dapiCtx = prgCtx.DSession()
		
		if isFeature( request, "revID" ) && isDefined( request.revID )

			nodeID = request.revID
			ret = $KPOEDPM.SQUtils.makeReleaseChangeable( prgCtx,nodeID )
			
			//get category info
			Dynamic		iniSQSettings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpoedpm', 'SQClassifications' )
			//iniSQSettings.SQHistCategory
			
			node = DAPI.GetNodeByID(dapiCtx.fSession, nodeID)
			catInfo = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, node, true )
			
			if catInfo.ok
				for key in Assoc.Keys(catInfo.attrData.fDefinitions)
					if Type(key) == ListType
						if key[1] == iniSQSettings.SQHistCategory
							ret.catdef = key
							break
						end
					end
				end
			end

		else

			ret = Assoc{ "ok": FALSE, "errMsg": "Revision ID is undefined." }

		end


		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )

	end

end
