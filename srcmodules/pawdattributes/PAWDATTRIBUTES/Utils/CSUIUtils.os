package PAWDATTRIBUTES::Utils

public object CSUIUtils inherits PAWDATTRIBUTES::PAWDAttributesRoot
	
	function Assoc expandPrototype( assoc prototype, assoc definition  )
		// added new features of attr definition
		prototype.settingsForClass = definition.settingsForClass
		prototype.settingsForRoles = definition.settingsForRoles
		prototype.settingsClassIsActive = definition.settingsClassIsActive
		prototype.settingsRoleIsActive = definition.settingsRoleIsActive
		// added new features for alpaca view
		prototype.isVisibleAttribute  = undefined
		prototype.isAvailableAttribute  = undefined
		return prototype
	end
	
	function Assoc fillExpandPrototype( Object prgCtx, assoc prototype, dynamic node, assoc definition )
		assoc visData = .getVisModeData( prgCtx, definition, node, definition.readOnly ) 
		prototype.isVisibleAttribute  = visData.visible
		prototype.isAvailableAttribute  = visData.available
		return prototype
	end
	
	function Assoc getVisModeData( Object prgCtx, assoc definition, dynamic node = undefined, Boolean readOnly = false )
		assoc check
		Boolean isAdmin = $RECMANSECURITY.Utils.IsAdminUser( prgCtx ),
				isVisible = true,
				isAvailable = true
				
		Integer	currentUserID = prgCtx.fUSession.fUserId
		if( isAdmin )
			return Assoc{ "visible":true, "available":true }
		end
		dynamic classItem 
		list 	assignedClass = {}
		if( isDefined( node ) && isNotError( node ) && isFeature(node, 'pID'))
			
			if( isFeature( definition, 'settingsClassIsActive' ) && definition.settingsClassIsActive == true )
				dynamic	settingsForClass = Web.fromJSON( definition.settingsForClass )
				check = $PAWDATTRIBUTES.Utils.getNodeClassifications( prgCtx, node.pID )
				if( check.ok && Length( check.value ) > 0 )
					assignedClass = check.value
				end
				if( length( assignedClass ) > 0 )
					for classItem in settingsForClass
						if( ( classItem.classId in assignedClass ) > 0 )
							if( isVisible )
								isVisible = !classItem.isInvisible
							end
							if( isAvailable )
								isAvailable = !classItem.isInavailable
							end
						end
					end
				end
			end
			if( isVisible && isFeature( definition, 'settingsRoleIsActive' ) && definition.settingsRoleIsActive == true )
				dynamic	settingsForRoles = Web.fromJSON( definition.settingsForRoles )
				dynamic role, uGr = $PAWDATTRIBUTES.Utils.getUserGroups( prgCtx, currentUserID )
				for role in settingsForRoles
					if( IsFeature( uGr, role.roleId ) && uGr.( role.roleId ) )
						if( isVisible )
							isVisible = !role.isInvisible
						end
						if( isAvailable )
							isAvailable = !role.isInavailable
						end
					end
				end
			end
		end
		return Assoc{ "visible":isVisible, "available":isAvailable }
	end
end