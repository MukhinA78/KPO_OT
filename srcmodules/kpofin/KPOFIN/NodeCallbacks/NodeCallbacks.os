package KPOFIN::NodeCallbacks

public object NodeCallbacks inherits LLIAPI::NodeCallbacks
	
	function void log( Dynamic errMsg, string fileName = $Kpofin.fLogFileName )
		
		$Kpofin.log( errMsg, fileName )
	end
	
	function string getStrPostingYear( object prgCtx, integer dictVal )
		if( isUndefined( dictVal ) )
			return ""
		end
		string sqlStr = "select [Attr_Year] from [KPO_FIN_InvoiceYears] where [Attr_RecordID]=%1"
		sqlStr = str.format( sqlStr, dictVal )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( !res.ok  || length( res) <= 0 )
			return ""
		end
		return res.data[1].Attr_Year
	end
	
	function string getLogicalParent( object prgCtx, integer nodeID, dynamic settings, dynamic trSettings = undefined )
		string sqlStr = "select	a.DataID, " + \
						"		case "
		
		if( trSettings && trSettings.rootfolder_ID )
			
			sqlStr +=	str.format( "when a.AncestorID = %1 then 'TrRequest' ", trSettings.rootfolder_ID ) 
		end
		
		sqlStr +=		"			when a.AncestorID = %2 then 'Accountant' " + \
						"			when a.AncestorID = %4 then 'User' " + \
						"			when a.AncestorID = %3 then 'For posting' " + \
						"			when a.AncestorID = %5 then 'Registrator' " + \
						"			when a.AncestorID = %6 then 'For Approval' " + \
						"			when a.AncestorID = %7 then 'APM' " + \
						"			when a.AncestorID = %8 then 'Treasury' " + \
						"			when a.AncestorID = %9 then 'Archive' " + \
						"		end LogicalParent " + \
						"from DTreeAncestors a " + \
						"where a.DataID = %1 " + \
						"and ( "
						
		if( trSettings && trSettings.rootfolder_ID )
			
			sqlStr +=	str.format("	a.AncestorID = %1/*TrRequest*/ or ", trSettings.rootfolder_ID )
		end
		
		sqlStr +=		"	a.AncestorID = %2/*Accountants*/ " + \
						"	or a.AncestorID = %4/*Departments*/ " + \
						"	or a.AncestorID = %3/*General accountants*/ " + \
						"	or a.AncestorID = %5/*Registrators*/ " + \
						"	or a.AncestorID = %6/*Section Head*/ " + \
						"	or a.AncestorID = %7/*Section APM*/ " + \
						"	or a.AncestorID = %8/*Treasury*/ " + \
						"	or a.AncestorID = %9/*Archive*/ " + \
						")"
		sqlStr = str.format( sqlStr, nodeID, 
			settings.invAccountantsParentID,
			settings.invGeneralAccountantsParentID,
			settings.invDepartmentsParentID,
			settings.invRegistratorsParentID,
			settings.invSHParentID,
			settings.invAPMParentID,
			settings.invTreasureParentID,
			settings.invArchiveParentID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( res.ok && length( res.data ) > 0 )
			return res.data[1].LogicalParent
		end
		return ""
	end
	
	function string getTwoLevelFolderName( object prgCtx, assoc settings, integer nodeID )
		string sqlStr = "select d.Name from DTreeAncestors a " + \
						"left join DTree d on d.DataID = a.AncestorID " + \
						"where a.DataID = %1 and " + \
						"	a.AncestorID in ( select DataID from DTree where ParentID in ( %2, %3, %4, %5, %6, %7, %8 ) )"
		sqlStr = str.format( sqlStr, nodeID, 
			settings.invAccountantsParentID,
			settings.invGeneralAccountantsParentID,
			settings.invDepartmentsParentID,
			settings.invRegistratorsParentID,
			settings.invSHParentID,
			settings.invTreasureParentID,
			settings.invArchiveParentID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( res.ok && length( res.data ) > 0 )
			return res.data[1].Name
		end
		return ""
	end
	
	function string getThreeLevelFolderName( object prgCtx, assoc settings, integer nodeID )
		string sqlStr = "with t(Name, DataID) " + \
						"as ( " + \
						"select d.Name, d.DataID from DTreeAncestors a " + \
						"left join DTree d on d.DataID = a.AncestorID " + \
						"where	a.DataID = %1 and " + \
						"		a.AncestorID in ( select DataID from DTree where ParentID in ( %2, %3, %4, %5, %6 ) ) " + \
						"), " + \
						"t2(Name, DataID) " + \
						"as ( " + \
						"select d.Name, d.DataID from DTree d " + \
						"inner join t on t.DataID = d.ParentID " + \
						") " + \
						"select d.Name, d.DataID from DTreeAncestors a " + \
						"left join DTree d on d.DataID = a.AncestorID " + \
						"where	a.DataID = %1 and " + \
						"		a.AncestorID in ( select DataID from t2 )"
		sqlStr = str.format( sqlStr, nodeID,
			settings.invAccountantsParentID,
			settings.invGeneralAccountantsParentID,
			settings.invDepartmentsParentID,
			settings.invRegistratorsParentID,
			settings.invSHParentID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( res.ok && length( res.data ) > 0 )
			return res.data[1].Name
		end
		return ""
	end
	
	function boolean availabilityDocCheck( object prgCtx, dapinode node, assoc settings )
		
		Boolean		go = false
		
		if IsError( settings ) || IsUnDefined( settings )
			
			return false
		end
			
		if !IsFeature( settings, 'FinanceInvoicesClassificationID' ) || IsUnDefined( settings.FinanceInvoicesClassificationID )
			
			return false
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		if ( !nodeClssifications.ok )
			
			return false
		end
		
		Dynamic	cl
		for cl in nodeClssifications.data
			if ( cl.pID == settings.FinanceInvoicesClassificationID )
				go = true
				break
			end
		end
		
		if( !go )
			return false
		end
		
		return true
	end
	
	function boolean availabilityAstDocCheck( object prgCtx, dapinode node, assoc settings )
		
		Boolean		go = false
		
		if IsError( settings ) || IsUnDefined( settings )
			
			return false
		end
			
		if !IsFeature( settings, 'FinanceAstanaInvoicesClassificationID' ) || IsUnDefined( settings.FinanceAstanaInvoicesClassificationID )
			
			return false
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		if ( !nodeClssifications.ok )
			
			return false
		end
		
		Dynamic	cl
		for cl in nodeClssifications.data
			if ( cl.pID == settings.FinanceAstanaInvoicesClassificationID )
				go = true
				break
			end
		end
		
		if( !go )
			return false
		end
		
		return true
	end
	
	function boolean availabilityForNodeByCompaundCheckByParent( object prgCtx, dapinode parentNode, assoc settings )
		Dynamic		cl
		Boolean		go = false
		
		if IsError( settings ) || IsUnDefined( settings )
			
			return false
		end
			
		if !IsFeature( settings, 'FinancecompoundInvoicesClassificationID' ) || IsUnDefined( settings.FinancecompoundInvoicesClassificationID )
			
			return false
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, parentNode, true )
		if ( !nodeClssifications.ok )
			
			return false
		end
		
		for cl in nodeClssifications.data
			if ( cl.pID == settings.FinanceCompoundInvoicesClassificationID )
				go = true
				break
			end
		end
		
		if( !go )
			return false
		end
		
		return true
	end
	
	function boolean availabilityForNodeByCompaundCheck( object prgCtx, dapinode node, assoc settings )
		Dynamic		cl
		Boolean		go = false
		
		DAPINODE parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.pParentID)
		if IsError( settings ) || IsUnDefined( settings )
			
			return false
		end
			
		if !IsFeature( settings, 'FinancecompoundInvoicesClassificationID' ) || IsUnDefined( settings.FinancecompoundInvoicesClassificationID )
			
			return false
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, parentNode, true )
		if ( !nodeClssifications.ok )
			
			return false
		end
		
		for cl in nodeClssifications.data
			if ( cl.pID == settings.FinanceCompoundInvoicesClassificationID )
				go = true
				break
			end
		end
		
		if( !go )
			return false
		end
		
		return true
	end
	
	function boolean availabilityCompaundCheck( object prgCtx, dapinode node, assoc settings )
		Dynamic		cl
		Boolean		go = false
		
		if IsError( settings ) || IsUnDefined( settings )
			
			return false
		end
			
		if !IsFeature( settings, 'FinancecompoundInvoicesClassificationID' ) || IsUnDefined( settings.FinancecompoundInvoicesClassificationID )
			
			return false
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		if ( !nodeClssifications.ok )
			
			return false
		end
		
		for cl in nodeClssifications.data
			if ( cl.pID == settings.FinanceCompoundInvoicesClassificationID )
				go = true
				break
			end
		end
		
		if( !go )
			return false
		end
		
		return true
	end
	
	function boolean availabilityAstCompaundCheck( object prgCtx, dapinode node, assoc settings )
		Dynamic		cl
		Boolean		go = false
		
		if IsError( settings ) || IsUnDefined( settings )
			
			return false
		end
			
		if !IsFeature( settings, 'FinanceAstCompoundInvoicesClassificationID' ) || IsUnDefined( settings.FinanceAstCompoundInvoicesClassificationID )
			
			return false
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		if ( !nodeClssifications.ok )
			
			return false
		end
		
		for cl in nodeClssifications.data
			if ( cl.pID == settings.FinanceAstCompoundInvoicesClassificationID )
				go = true
				break
			end
		end
		
		if( !go )
			return false
		end
		
		return true
	end
end
