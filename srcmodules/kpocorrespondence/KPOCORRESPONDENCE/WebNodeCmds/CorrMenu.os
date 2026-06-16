package KPOCORRESPONDENCE::WebNodeCmds

public object CorrMenu inherits KPOCORRESPONDENCE::#'KPOCORRESPONDENCE WebNodeCmd'#
	override	Boolean	fEnabled = false //this object is abstract and parent for AddAttachment, AttTranslation and AddATSProcess
	override	Integer	fMenuSectionID = 1
	override	String	fQueryString = 'func=kpocorrespondence.addAttachment&origID=%1&type=%2'
	override	Boolean	fIncludeNextURL = TRUE
				String	fType
	
	override function List _Nodetypes()	
		return	{144}
	end
	
	/*
	* Generate the query string part of the URL for this WebNodeCmd.  If any values
	* need to be percent-encoded, use Web.EncodeForURL in this function. See RFC 3986 
	* <URL:http://www.ietf.org/rfc/rfc3986.txt> for details about percent-encoding.
	*
	* @param {Record} args		Request parameters
	* @param {Dynamic} node		WebNodes view row
	*
	* @return {String}
	*
	* @protected
	*/
	override function String _QueryString(\
		Record		args, \
		Dynamic		node )
		
		String		queryString
		
		queryString = Str.Format( .fQueryString, node.dataID, .fType)
		
		return queryString
	end
	
	override function Boolean _SubclassIsEnabled(\
		Object	prgCtx,\				//	Program session.
		Dynamic	node,\					//	WebNodes view row.
		Dynamic	parent = Undefined )	//	WebNodes view row.
		
		Assoc	status
		Integer	permMask
		Object	llNode
		
		Boolean	retVal = FALSE
		Dynamic res
		
		permMask = $LLIApi.NodeUtil.PermListToMask( { $PModify } )
		//check nodify permissions
		if ( ( node.Permissions & permMask ) == permMask )
			
			llNode = $LLIApi.LLNodeSubsystem.GetItem( node.Subtype )
			
			status = llNode.IsEditable( prgCtx.DSession(), node )
			
			if status.Ok
				
				//read settings
				res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'CorrSettings' )
				
				if IsUndefined( res ) or IsError( res )
					return false
				end
				
				Integer categoryID 	= res.categoryID
				Integer profileTypeAttrID 	= res.profileTypeAttrID
					
				//read category "correspondence profile"
				res = $PAWDATTRIBUTES.Utils.getAttrValue (prgCtx, node.DataID, categoryID, profileTypeAttrID )
				
				if !(res.ok && Length(res.value) > 0)
					return false
				end
				
				if res.value[1] == "Original"
					retVal = TRUE
				end
			end
		end
		
		return retVal
	end
end
