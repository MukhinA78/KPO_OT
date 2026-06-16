package KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL

public object #'TransmittalTask LLNode'# inherits TRANSMITTAL::#'TransmittalTask LLNode'#

	override	Boolean	fEnabled = TRUE

	override function Assoc NodeSetAttributesFromRequest( \
		DAPINODE	node, \
		Dynamic		info, \
		Dynamic		context )
		
		Assoc		result
		Assoc		rtnval
		Boolean		fullEdit
		Date		now
		Dynamic		apiError
		Dynamic		extendedData
		String		errMsg
		
		Boolean		create = IsFeature( info, "CreateNode" ) && info.CreateNode
		Boolean		ok = TRUE
		Dynamic		request = info.Request
		Integer		oldStatus = node.pStatus
		List		newAssignees
		Object		dapiCtx = info.DapiCtx
		Object		nodeUtil = $LLIAPI.NodeUtil
		
		
		now = CAPI.Now( dapiCtx.fDBConnect.fConnection )
		
		//	Extract an extended data.
		
		extendedData = node.pExtendedData
		
		// Save Transmittal ID
	
		if IsFeature(request, 'TransmittalID')
			extendedData.TransmittalID = request.TransmittalID
		end
		
		// Save Folder ID
		
		if IsFeature(request, 'FolderID')
			extendedData.FolderID = request.FolderID
		end	
		
		// Save Recipient ID
		
		if IsFeature(request, 'RecipientId')
			extendedData.RecipientId = request.RecipientID
		end		
		
		//	Save comments
	
		if IsFeature( request, 'Comments' )
			extendedData.Comments = request.Comments
		end
			
		//	Save status.
		
		if IsFeature( request, 'Status' )
			node.pStatus = request.Status
			extendedData.UserLastUpdatedStatus = info.DapiCtx.fUserId
		end
		
		fullEdit = create || \
				   nodeUtil.CheckPermissions( node, { $PEditPerms } ) || \
				   ( nodeUtil.CheckPermissions( node, { $PModify } ) && Assoc.IsKey( CAPI.RightsSet( dapiCtx.fDbConnect.fLogin ), node.pCreatedBy ) )
		
		if fullEdit
		
			//	Save instructions				
			if IsFeature( request, 'Instructions' )
				extendedData.Instructions = request.Instructions
			end
			
			//TL Save review documents list
			if ( IsFeature( request, 'reviewDocs' ) )
				extendedData.reviewDocs = request.reviewDocs
			end
			
			//TL Save discipline Data
			if ( IsFeature( request, 'Discipline' ) )
				extendedData.Discipline = request.Discipline
			end
			
			//TL Save Role Key
			if ( IsFeature( request, 'RoleKey' ) )
				extendedData.RoleKey = request.RoleKey
			end

			// Check if task is acceptor only
			
			if IsFeature( request, 'AcceptorOnly' )
				node.pExAtt1 = '1'
			else
				node.pExAtt1 = '0'
			end
			
			//	Save priority.
		
			if IsFeature( request, 'Priority' )
				node.pPriority = request.Priority
			end
			
			// Save Assignees
			// Assignees are updated in the SubClassPost method.
			// Here, determine if the DateAssigned changes.
			// Also, determine what DTree.AssignedTo should be --
			// 0 means unassigned, 1 or -1 means assigned.
			// This value must change when assignment changes in order
			// for task notification to work.
	
			if ( IsFeature( request, 'AssignedTo' ) )
	
				// For Multiple Assignees:
				// If a single value is supplied for AssignedTo, make it into a list.
				// Convert a zero value to the empty list.
	
				if ( Type( request.AssignedTo ) == ListType )
					newAssignees = request.AssignedTo
				elseif (request.AssignedTo == 0)
					newAssignees  = {}	// empty list means unassigned
				else
					newAssignees = { request.AssignedTo }
				end
				
				if  ( create || IsNotSet( node.pID ) )
					
					if ( Length( newAssignees ) > 0 )
						info.AssignedTo = newAssignees
						node.pAssignedTo = 1
					else
						node.pAssignedTo = 0
					end
					
				else
					result = .NodeAssignees( node, info.DapiCtx.fPrgCtx )
					
					if result.OK
						if ( List.Sort( result.contents ) != List.Sort( newAssignees ) )
							info.AssignedTo = newAssignees
							
							if ( 0 ==  node.pAssignedTo )
								if ( Length( newAssignees ) > 0 )
									node.pAssignedTo = 1
								end
							else
								if ( 0 == Length( newAssignees ) )
									node.pAssignedTo = 0
								else
									if ( 1 == node.pAssignedTo )
										node.pAssignedTo = -1
									else
										node.pAssignedTo = 1
									end
								end
							end
						end
					else
						ok = FALSE
						ErrMsg = result.ErrMsg
						apiError = result.ApiError
					end
				end
			end
			
			// record Date Assigned
			
			if IsDefined( info.AssignedTo )
				node.pDateAssigned = ( Length( info.AssignedTo ) > 0 ? now : undefined )
			end
			
			//	Set milestone.
			
			if IsFeature( request, 'Milestone' )
				node.pMajor = request.Milestone
			end
			
			//	Save start date.
			
			if IsFeature( request, 'DateStarted' )
				node.pDateStarted = request.DateStarted
			end
		
			//	Save date due
			
			if IsFeature( request, 'DateDue' )
				node.pDateDue = request.DateDue
			end
		else //TEM 27.07.2023 - for Performers reassign
			
			if IsFeature( info, 'editPerformer' ) && info.editPerformer
				
				if ( IsFeature( request, 'AssignedTo' ) )
	
					// For Multiple Assignees:
					// If a single value is supplied for AssignedTo, make it into a list.
					// Convert a zero value to the empty list.
		
					if ( Type( request.AssignedTo ) == ListType )
						newAssignees = request.AssignedTo
					elseif (request.AssignedTo == 0)
						newAssignees  = {}	// empty list means unassigned
					else
						newAssignees = { request.AssignedTo }
					end
					
					if  ( create || IsNotSet( node.pID ) )
						
						if ( Length( newAssignees ) > 0 )
							info.AssignedTo = newAssignees
							node.pAssignedTo = 1
						else
							node.pAssignedTo = 0
						end
						
					else
						result = .NodeAssignees( node, info.DapiCtx.fPrgCtx )
						
						if result.OK
							if ( List.Sort( result.contents ) != List.Sort( newAssignees ) )
								info.AssignedTo = newAssignees
								
								if ( 0 ==  node.pAssignedTo )
									if ( Length( newAssignees ) > 0 )
										node.pAssignedTo = 1
									end
								else
									if ( 0 == Length( newAssignees ) )
										node.pAssignedTo = 0
									else
										if ( 1 == node.pAssignedTo )
											node.pAssignedTo = -1
										else
											node.pAssignedTo = 1
										end
									end
								end
							end
						else
							ok = FALSE
							ErrMsg = result.ErrMsg
							apiError = result.ApiError
						end
					end
				end
				
				// record Date Assigned
				
				if IsDefined( info.AssignedTo )
					node.pDateAssigned = ( Length( info.AssignedTo ) > 0 ? now : undefined )
				end
				
			end
			
		end
		
		//	Set started date if status is any 'active' status.
		
		if ( node.pStatus > 0 ) && ( oldStatus != node.pStatus )
			if IsUndefined( node.pDateStarted )
				node.pDateStarted = now	
			end
		end
		
		//	Set completed date if status is any 'completed' status.
	
		if ( node.pStatus < 0 ) && ( oldStatus != node.pStatus )
			node.pDateCompleted = now
		
		elseif ( node.pStatus >= 0 )
		
			node.pDateCompleted = UNDEFINED
		end
			
		//	Make sure date started and due are in order
		// 	05.07.2022 Commented
		/* 
		if IsDefined( node.pDateStarted ) && \
				IsDefined( node.pDateDue ) && \
			   ( node.pDateStarted >= node.pDateDue )

			ok = FALSE
			errMsg = [Task_ErrMsg.StartDateShouldBeBeforeDueDate]

		end
		*/
		//	Save any extended data
		
		node.pExtendedData = extendedData
		
		// return status
			
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end


	override function Assoc CheckAssign(
		DAPINODE		node,
		Object			context,
		List			assignees		= {} )


		Dynamic apiError
		Boolean havePermissions
		Assoc   retVal
		String  errMsg = UNDEFINED
		Boolean ok = TRUE
		Assoc	assigneesOld
		Boolean	isAssignee = false
		Dynamic	user
		Object	llnode = $LLIAPI.LLNodeSubSystem.getItem( node.pSubType )
		
		// check that user has permission to reassign a task

		havePermissions = $LLIAPI.NodeUtil.CheckPermissions( node, { $PEditPerms } ) || 
			( ( $LLIAPI.NodeUtil.CheckPermissions( node, { $PModify } ) ) && 
			( node.pCreatedBy in context.fDbConnect.GetRightsList() ) )
			
		// check that user is assignee
		
		assigneesOld = llnode.NodeAssigneesDetailed( node, context.fDSession.fPrgCtx )
		for user in assigneesOld.contents
			if ( user.ID ==  context.fUserID)
				isAssignee = true
				break
			end
		end
		
		//if !havePermissions
		if !( havePermissions || isAssignee )

			ok = FALSE
			errMsg = Str.Format(
						[LLAPI_LLNodeErr.CouldNotUpdate12],
						node.pName,
						[Task_ErrMsg.YouCannotChangeItsAssignees] )

		end

		retVal.OK = ok
		retVal.ErrMsg = errMsg
		retVal.ApiError = apiError

		return retVal

	end

end

