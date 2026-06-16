package KPOJOC::NodeCallbacks::JOC

public object RenameAfterAddNewSignedVersion inherits KPOJOC::NodeCallbacks
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {144}
	
	/*
	 * Called after a version is added to an object.
	 * 
	 * @param {Object} dapiCtx
	 * @param {DAPINODE} node
	 * @param {Dynamic} addVerInfo
	 * @param {Dynamic} context
	 * 
	 * @return {Assoc}
	 * @return {Boolean} ok
	 * @return {String} errMsg
	 * @return {Dynamic} apiError
	 */
	override function Assoc CBAddVersionPost(\
			Object		dapiCtx,\
			DAPINODE	node,\
			Dynamic		addVerInfo,\
			Dynamic		context = UNDEFINED )

		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError

		Boolean		ok = TRUE


		if ( addVerInfo.isFirstVersion )

			//
			// The first version of the object is being added 
			//
			// do nothing
		else
			// we need change extension in node name like new file extension
			// example: node name - Cover_Sheet_12.doc, first version - coversheet.doc, second version - coversheet.pdf
			// we need rename node to Cover_Sheet_12.pdf
			Object prgCtx = dapiCtx.fPrgCtx
			Assoc res = $KPOJOC.ResolutionsUtils.CheckInResolutionFolder(prgCtx, node.pID)
			if res.ok
				List nodeNameParts = Str.Elements(node.pName, ".")
				if length(nodeNameParts) < 2
					return assoc{ "ok":true, "errMsg":""}
				end
				String nodeExtension = nodeNameParts[-1]
				if Str.Upper(nodeExtension) == Str.Upper(addVerInfo.fileType)
					return assoc{ "ok":true, "errMsg":""}
				end
				//check filetype of popular filetypes
				String mimeType = $WebDsp.MimeTypePkg.GetFileExtMIMEType(nodeExtension)
				if IsUndefined(mimeType)
					nodeNameParts = {@nodeNameParts, addVerInfo.fileType}
				else
					nodeNameParts[-1] = addVerInfo.fileType
				end
				
				String newNodeName = Str.Catenate(nodeNameParts, ".")[:-2] //truncate last added dot symbol
				
				$KPOJOC.ResolutionsUtils.renameNode(prgCtx, node, newNodeName)
			end
		end
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError

		return rtnVal

	end

end
