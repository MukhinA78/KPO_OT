package KPOPOSTPREAWARD::WebNoneCmds

public Object InitiatePAFeedBackWorkflow inherits WFINITIATEFROMITEM::WFInitiateFromItemWebNodeCmds::InitiateWorkflow::InitiateFolderWorkflow

	override	String	fName = "Initiate Post-Award FeedBack Workflow"
	override	Boolean	fEnabled = true
	override	String	fInitAction = 'initiatepafeedbackworkflow'

	override function List _Nodetypes()
		
		return	{ $TypePostAwardFeedBack }
	end
	
	override function Boolean _SubclassIsEnabled(\
		Object		prgCtx,\					//	Program session.
		Dynamic		node,\						//	WebNodes view row.
		Dynamic		parent		= Undefined )	//	WebNodes view row.
		
		DAPINODE	parentNode, docNode
		Assoc		volumeInfo
		Boolean		enabled = TRUE
		Object		dSession = prgCtx.DapiSess()
		
		if !( node.subtype in $WFInitiateFromItem.fItemTypes )
			
			enabled = false
		end
		
		if enabled && ! ._WFInitIsEnabled( prgCtx, node, parent )
			
			enabled = false
		end
		
		if enabled
			
			parentNode = DAPI.GetNodeByID( dSession, DAPI.BY_DATAID, node.parentID )
			docNode = DAPI.GetNodeByID( dSession, DAPI.BY_DATAID, node.dataID )
			
			if IsError( docNode ) || IsError( parentNode )
				
				enabled = false
			end
		end
		
		// Check if it is in a WF attachment by checking for the ownerID
		
		if ( enabled )
			
			volumeInfo = $LLIAPI.NodeUtil.RootInfoGet( docNode )
			if (	!volumeInfo.OK || 
					volumeInfo.SubType == $TypeVolWorkflow || 
					volumeInfo.SubType == $TypeVolEditWorkflow )
				
				enabled = FALSE
			end
		end
		
		if enabled && ! ._WFInitIsEnabled2( prgCtx, node, parent, docNode, volumeInfo )
			
			enabled = false
		end
		
		if ( enabled )
			
			if ( docNode.pReserved != DAPI.NODE_NOT_RESERVED )
				
				enabled = FALSE
			end
		end
		
		//only users, who have $PModify and $PCheckout permission on the file, can see initiate workflow tab
		// should be specified on the initiation tab
		
		if ( enabled == TRUE )
			
			// enabled = $LLIApi.NodeUtil.CheckPermissions( docNode, { $PModify, $PCheckout } )
			
		end
		
		return enabled
	end
end
