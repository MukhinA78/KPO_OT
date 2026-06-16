package KPOFIN::NodeCallbacks::MoveInvoice

public object MoveInvoiceCheck inherits KPOFIN::NodeCallbacks::NodeCallbacks
	
	function boolean checkAccountantsLogic( assoc settings, assoc updateInfo )
		
		integer i
		record attr
		boolean go = false
		for( i = 1; i<=length( updateInfo.valueChanges ); i += 1)
			attr = updateInfo.valueChanges[ i ]
			integer AttrID = attr.AttrID
			if( AttrID in {
				settings.StatusAttributeID,
				settings.FIAttributeID,
				settings.PostingYearAttributeID,
				settings.DepartmentCodeAttributeID,
				settings.VendorCodeAttributeID,
				settings.DueDateAttributeID
			} )
				if( attr.Old != attr.New )
					go = true
					break
				end
			end
		end
		
		return go
	end
	
	function boolean checkAPMLogic( assoc settings, assoc updateInfo )
		
		return true
		/*
		integer i
		record attr
		boolean go = false
		for( i = 1; i<=length( updateInfo.valueChanges ); i += 1)
			attr = updateInfo.valueChanges[ i ]
			integer AttrID = attr.AttrID
			if( AttrID in {
				settings.StatusAttributeID,
				settings.FIAttributeID,
				settings.PostingYearAttributeID,
				settings.DepartmentCodeAttributeID,
				settings.VendorCodeAttributeID,
				settings.DueDateAttributeID,
				settings.CurrencyAttributeID,
				settings.ReferenceAttributeID
			} )
				if( attr.Old != attr.New )
					go = true
					break
				end
			end
		end
		
		return go
		*/
	end
	
	function boolean checkDepartmentsLogic( assoc settings, assoc updateInfo )
		
		return true
		/*
		integer i
		record attr
		boolean go = false
		for( i = 1; i<=length( updateInfo.valueChanges ); i += 1)
			attr = updateInfo.valueChanges[ i ]
			integer AttrID = attr.AttrID
			if( AttrID in {
				settings.StatusAttributeID,
				settings.FIAttributeID,
				settings.PostingYearAttributeID,
				settings.DepartmentCodeAttributeID,
				settings.VendorCodeAttributeID,
				settings.DueDateAttributeID,
				settings.CurrencyAttributeID,
				settings.ReferenceAttributeID
			} )
				if( attr.Old != attr.New )
					go = true
					break
				end
			end
		end
		
		return go
		*/
	end
	
	function boolean checkRegistratorsLogic( assoc settings, assoc updateInfo )
		
		return true
		/*
		integer i
		record attr
		boolean go = false
		for( i = 1; i<=length( updateInfo.valueChanges ); i += 1)
			attr = updateInfo.valueChanges[ i ]
			integer AttrID = attr.AttrID
			if( AttrID in {
				settings.StatusAttributeID,
				settings.FIAttributeID,
				settings.PostingYearAttributeID,
				settings.DepartmentCodeAttributeID,
				settings.VendorCodeAttributeID,
				settings.DueDateAttributeID,
				settings.CurrencyAttributeID,
				settings.ReferenceAttributeID
			} )
				if( attr.Old != attr.New )
					go = true
					break
				end
			end
		end
		
		return go
		*/
	end
	
	function boolean checkGeneralAccountantsLogic( assoc settings, assoc updateInfo )
		
		integer i
		record attr
		boolean go = false
		for( i = 1; i<=length( updateInfo.valueChanges ); i += 1)
			attr = updateInfo.valueChanges[ i ]
			integer AttrID = attr.AttrID
			if( AttrID in {
				settings.StatusAttributeID,
				settings.FIAttributeID,
				settings.PostingYearAttributeID,
				settings.DepartmentCodeAttributeID,
				settings.VendorCodeAttributeID,
				settings.DueDateAttributeID,
				settings.CurrencyAttributeID,
				settings.ReferenceAttributeID
			} )
				if( attr.Old != attr.New )
					go = true
					break
				end
			end
		end
		
		return go
	end
	
	function boolean checkSHLogic( assoc settings, assoc updateInfo )
		
		return true
		/*
		integer i
		record attr
		boolean go = false
		for( i = 1; i<=length( updateInfo.valueChanges ); i += 1)
			attr = updateInfo.valueChanges[ i ]
			integer AttrID = attr.AttrID
			if( AttrID in {
				settings.StatusAttributeID,
				settings.FIAttributeID,
				settings.PostingYearAttributeID,
				settings.DepartmentCodeAttributeID,
				settings.VendorCodeAttributeID,
				settings.DueDateAttributeID,
				settings.CurrencyAttributeID,
				settings.ReferenceAttributeID
			} )
				if( attr.Old != attr.New )
					go = true
					break
				end
			end
		end
		
		return go
		*/
	end
	
	function boolean checkArchiveLogic( assoc settings, assoc updateInfo )
		
		return true
		/*
		integer i
		record attr
		boolean go = false
		for( i = 1; i<=length( updateInfo.valueChanges ); i += 1)
			attr = updateInfo.valueChanges[ i ]
			integer AttrID = attr.AttrID
			if( AttrID in {
				settings.StatusAttributeID,
				settings.FIAttributeID,
				settings.PostingYearAttributeID,
				settings.DepartmentCodeAttributeID,
				settings.VendorCodeAttributeID,
				settings.DueDateAttributeID,
				settings.CurrencyAttributeID,
				settings.ReferenceAttributeID
			} )
				if( attr.Old != attr.New )
					go = true
					break
				end
			end
		end
		
		return go
		*/
	end
	
	function boolean checkTreasuryLogic( assoc settings, assoc updateInfo )
		
		return true
		/*
		integer i
		record attr
		boolean go = false
		for( i = 1; i<=length( updateInfo.valueChanges ); i += 1)
			attr = updateInfo.valueChanges[ i ]
			integer AttrID = attr.AttrID
			if( AttrID in {
				settings.StatusAttributeID,
				settings.FIAttributeID,
				settings.PostingYearAttributeID,
				settings.DepartmentCodeAttributeID,
				settings.VendorCodeAttributeID,
				settings.DueDateAttributeID,
				settings.CurrencyAttributeID,
				settings.ReferenceAttributeID
			} )
				if( attr.Old != attr.New )
					go = true
					break
				end
			end
		end
		
		return go
		*/
	end
end
