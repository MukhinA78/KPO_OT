package KPOTRANSMITTALEXTENSION::NodeCallbacks

public Object TransmittalTaskCallback inherits KPOTRANSMITTALEXTENSION::NodeCallbacks

	override	Boolean	fEnabled = TRUE
	override	List	fSubTypes = {31402}

	/**
	 * Called after a node is created.  Allows for customized changes to occur.
	 *
	 * To access multilingual metadata you need to access node.pMultilingual which
	 * is a RecArray in the following format:
	 * 	LanguageCode	- a string representing the Language code in the format xx_yyy (eg. en_US)
	 * 	Name			- the name corresponding to the Language code
	 * 	DComment		- the description corresponding to the Language code
	 *
	 * @param {Object} dapiCtx 
	 * @param {DAPINODE} node 
	 * @param {Assoc} createInfo 
	 * @param {Dynamic} context 
	 *
	 * @return {Assoc} 
	 * @returnFeature {Boolean} ok 
	 * @returnFeature {String} errMsg 
	 * @returnFeature {Dynamic} apiError 
	 *
	 */
	override function Assoc CBCreate(\
		Object			dapiCtx,\
		DAPINODE		node,\
		Assoc			createInfo,\
		Dynamic			context )
		
		Assoc	rtnVal
		String	errMsg
		Dynamic	apiError
		Integer	userID
		Object	prgCtx = dapiCtx.fPrgCtx
		
		Boolean	ok = TRUE
		
		//check if applicable
		if isDefined(node) && isDefined(createInfo) && ( Str.Locate( node.pNAME, 'VDRECM' ) != undefined )
			if isFeature(node, "pStatus") && ( node.pStatus in {0,1,2} ) && isFeature(createInfo, "AssignedTo")
				for userID in createInfo.AssignedTo
					$KPOTRANSMITTALEXTENSION.Utils.bravaLicCheck( prgCtx, userID )
				end
			end
		end
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError

		return rtnVal

	end

	/**
	 * Called after a node is updated.  Allows for customized changes to occur.
	 *
	 * To access multilingual metadata you need to access node.pMultilingual which
	 * is a RecArray in the following format:
	 * 	LanguageCode	- a string representing the Language code in the format xx_yyy (eg. en_US)
	 * 	Name			- the name corresponding to the Language code
	 * 	DComment		- the description corresponding to the Language code
	 *
	 * @param {Object} dapiCtx 
	 * @param {DAPINODE} node 
	 * @param {Assoc} updateInfo 
	 * @param {Dynamic} context 
	 *
	 * @return {Assoc} 
	 * @returnFeature {Boolean} ok 
	 * @returnFeature {String} errMsg 
	 * @returnFeature {Dynamic} apiError 
	 */
	override function Assoc CBUpdate(\
		Object			dapiCtx,\
		DAPINODE		node,\
		Assoc			updateInfo,\
		Dynamic			context )

		Assoc	rtnVal
		String	errMsg
		Dynamic	apiError
		Integer	userID
		Object	prgCtx = dapiCtx.fPrgCtx

		Boolean	ok = TRUE

		//check if applicable
		if isDefined(node) && isDefined(updateInfo) && ( Str.Locate( node.pNAME, 'VDRECM' ) != undefined )
			if isFeature(node, "pStatus") && ( node.pStatus in {0,1,2} ) && isFeature(updateInfo, "AssignedTo")
				for userID in updateInfo.AssignedTo
					$KPOTRANSMITTALEXTENSION.Utils.bravaLicCheck( prgCtx, userID )
				end
			end
		end
		

		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError

		return rtnVal

	end


end
